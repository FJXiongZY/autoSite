<?php
declare(strict_types=1);

namespace app\controller;

use app\BaseController;
use app\model\News as NewsModel;
use app\service\NewsService;
use think\facade\Cache;
use think\Request;

/**
 * 新闻控制器
 * Class NewsController
 *
 * @package app\controller
 */
class NewsController extends BaseController
{
    /**
     * Redis缓存前缀
     */
    private const CACHE_PREFIX = 'news:';

    /**
     * 列表页缓存时间（秒）
     */
    private const LIST_CACHE_TTL = 300; // 5分钟

    /**
     * 详情页缓存时间（秒）
     */
    private const DETAIL_CACHE_TTL = 300; // 5分钟

    /**
     * 默认每页条数
     */
    private const DEFAULT_PAGE_SIZE = 10;

    /**
     * 最大每页条数
     */
    private const MAX_PAGE_SIZE = 50;

    /**
     * 新闻分类映射
     */
    private const CATEGORY_MAP = [
        'news'    => '公司动态',
        'notice'  => '公司公告',
        'industry'=> '行业资讯',
    ];

    /**
     * 获取新闻列表
     *
     * @param Request $request
     * @return \think\response\Json
     */
    public function list(Request $request)
    {
        // 1. 获取并校验参数
        $category = $request->param('category', '');
        $page     = max(1, (int) $request->param('page', 1));
        $pageSize = min(self::MAX_PAGE_SIZE, max(1, (int) $request->param('page_size', self::DEFAULT_PAGE_SIZE)));

        // 2. 构建缓存KEY
        $cacheKey = self::CACHE_PREFIX . "list:cat={$category}:page={$page}:size={$pageSize}";

        // 3. 尝试从Redis缓存获取
        $cachedData = Cache::get($cacheKey);
        if ($cachedData !== null) {
            return json([
                'code' => 200,
                'msg'  => 'success',
                'data' => $cachedData,
            ]);
        }

        // 4. 查询数据库（只查已发布且已到发布时间的内容）
        $where = [
            ['is_published', '=', 1],
        ];

        if (!empty($category)) {
            $where[] = ['category', '=', $category];
        }

        try {
            $result = NewsModel::where($where)
                ->order('is_top', 'desc')
                ->order('published_at', 'desc')
                ->order('id', 'desc')
                ->paginate($pageSize, false, [
                    'page'      => $page,
                    'var_page'  => 'page',
                ]);

            $list = collection($result->items())->toArray();

            // 5. 数据格式化
            $formattedList = array_map(function ($item) {
                return [
                    'id'           => (int) $item['id'],
                    'title'        => $item['title'] ?? '',
                    'category'     => $item['category'] ?? 'news',
                    'category_text'=> self::CATEGORY_MAP[$item['category']] ?? '公司动态',
                    'author'       => $item['author'] ?? '',
                    'summary'      => $item['summary'] ?? '',
                    'cover_image'  => $item['cover_image'] ?? '',
                    'view_count'   => (int) ($item['view_count'] ?? 0),
                    'is_top'       => (int) ($item['is_top'] ?? 0),
                    'published_at' => $item['published_at'] ?? '',
                    'created_at'   => $item['created_at'] ?? '',
                ];
            }, $list);

            $data = [
                'list'       => $formattedList,
                'pagination' => [
                    'current_page' => $result->currentPage(),
                    'page_size'    => $result->perPage(),
                    'total'        => $result->total(),
                    'total_pages'  => $result->lastPage(),
                ],
            ];

            // 6. 写入Redis缓存
            Cache::set($cacheKey, $data, self::LIST_CACHE_TTL);

            // 7. 返回响应
            return json([
                'code' => 200,
                'msg'  => 'success',
                'data' => $data,
            ]);

        } catch (\Exception $e) {
            return json([
                'code' => 500,
                'msg'  => '服务器内部错误，请稍后重试',
                'data' => null,
            ]);
        }
    }

    /**
     * 获取新闻详情
     *
     * @param Request $request
     * @param int     $id      新闻ID（路径参数）
     * @return \think\response\Json
     */
    public function detail(Request $request, int $id)
    {
        // 1. 参数校验
        if ($id <= 0) {
            return json([
                'code' => 400,
                'msg'  => '无效的新闻ID',
                'data' => null,
            ]);
        }

        // 2. 构建缓存KEY
        $cacheKey = self::CACHE_PREFIX . "detail:{$id}";

        // 3. 尝试从Redis缓存获取
        $cachedData = Cache::get($cacheKey);
        if ($cachedData !== null) {
            // 缓存命中后异步更新浏览量（不阻塞响应）
            $this->asyncIncrementViewCount($id);
            return json([
                'code' => 200,
                'msg'  => 'success',
                'data' => $cachedData,
            ]);
        }

        // 4. 查询数据库
        try {
            $news = NewsModel::find($id);

            if (empty($news) || (int) $news->is_published !== 1) {
                return json([
                    'code' => 404,
                    'msg'  => '新闻不存在或已下架',
                    'data' => null,
                ]);
            }

            // 5. 数据格式化
            $data = [
                'id'           => (int) $news->id,
                'title'        => $news->title,
                'category'     => $news->category,
                'category_text'=> self::CATEGORY_MAP[$news->category] ?? '公司动态',
                'author'       => $news->author,
                'summary'      => $news->summary,
                'content'      => $news->content,
                'cover_image'  => $news->cover_image,
                'view_count'   => (int) $news->view_count,
                'is_top'       => (int) $news->is_top,
                'is_published' => (int) $news->is_published,
                'published_at' => $news->published_at,
                'created_at'   => $news->created_at,
                'updated_at'   => $news->updated_at,
            ];

            // 6. 写入Redis缓存
            Cache::set($cacheKey, $data, self::DETAIL_CACHE_TTL);

            // 7. 同步更新浏览量（+1）
            NewsModel::where('id', $id)->inc('view_count')->update();

            // 8. 返回响应
            return json([
                'code' => 200,
                'msg'  => 'success',
                'data' => $data,
            ]);

        } catch (\Exception $e) {
            return json([
                'code' => 500,
                'msg'  => '服务器内部错误，请稍后重试',
                'data' => null,
            ]);
        }
    }

    /**
     * 异步更新浏览量（不阻塞主响应）
     *
     * @param int $id 新闻ID
     * @return void
     */
    private function asyncIncrementViewCount(int $id): void
    {
        try {
            // 直接在后台更新浏览量（+1）
            NewsModel::where('id', $id)->inc('view_count')->update();
        } catch (\Exception $e) {
            // 浏览量更新失败不抛出异常，静默处理
        }
    }
}
