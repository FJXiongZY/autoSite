<?php
declare(strict_types=1);

namespace app\controller;

use app\BaseController;
use app\model\ContactForm as ContactFormModel;
use think\Request;
use think\response\Json;

/**
 * 联系表单控制器
 * Class ContactController
 *
 * @package app\controller
 */
class ContactController extends BaseController
{
    /**
     * Redis限流缓存前缀
     */
    private const RATE_LIMIT_PREFIX = 'contact:ratelimit:';

    /**
     * 限流时间窗口（秒）
     */
    private const RATE_LIMIT_WINDOW = 60; // 1分钟

    /**
     * 限流最大请求次数
     */
    private const RATE_LIMIT_MAX = 3; // 1分钟内最多提交3次

    /**
     * 提交联系表单
     *
     * @param Request $request
     * @return Json
     */
    public function submit(Request $request): Json
    {
        // 1. 获取客户端IP
        $ipAddress = $request->ip(0, false) ?: '';

        // 2. 限流检查
        $rateLimitKey = self::RATE_LIMIT_PREFIX . $ipAddress;
        $submitCount = (int) cache($rateLimitKey);

        if ($submitCount >= self::RATE_LIMIT_MAX) {
            return json([
                'code' => 429,
                'msg'  => '提交过于频繁，请稍后再试',
                'data' => null,
            ]);
        }

        // 3. 获取并验证请求参数
        $params = [
            'name'    => $request->param('name', ''),
            'company' => $request->param('company', ''),
            'email'   => $request->param('email', ''),
            'phone'   => $request->param('phone', ''),
            'subject' => $request->param('subject', ''),
            'message' => $request->param('message', ''),
        ];

        // 4. 参数验证规则
        $errors = $this->validateParams($params);

        // 5. 如果有验证错误，返回422
        if (!empty($errors)) {
            return json([
                'code' => 422,
                'msg'  => '参数验证失败',
                'data' => [
                    'errors' => $errors,
                ],
            ]);
        }

        // 6. 构建入库数据
        $insertData = [
            'name'       => trim($params['name']),
            'company'    => trim($params['company']),
            'email'      => trim($params['email']),
            'phone'      => trim($params['phone']),
            'subject'    => trim($params['subject']),
            'message'    => trim($params['message']),
            'source'     => 'website',
            'ip_address' => $ipAddress,
            'user_agent' => substr($request->header('user-agent', ''), 0, 500),
            'status'     => 0, // 0=待处理
        ];

        // 7. 写入数据库
        try {
            $model = new ContactFormModel();
            $result = $model->save($insertData);

            if (!$result) {
                return json([
                    'code' => 500,
                    'msg'  => '提交失败，请稍后重试',
                    'data' => null,
                ]);
            }

            $insertId = $model->id;

        } catch (\Exception $e) {
            return json([
                'code' => 500,
                'msg'  => '提交失败，请稍后重试',
                'data' => null,
            ]);
        }

        // 8. 更新限流计数器（+1）
        cache($rateLimitKey, $submitCount + 1, self::RATE_LIMIT_WINDOW);

        // 9. 返回成功响应
        return json([
            'code' => 200,
            'msg'  => '提交成功！我们将在24小时内与您联系',
            'data' => [
                'id' => $insertId,
            ],
        ]);
    }

    /**
     * 参数验证
     *
     * @param array $params
     * @return array 错误信息数组，无错误时返回空数组
     */
    private function validateParams(array $params): array
    {
        $errors = [];

        // 姓名：必填，长度2~100
        if (empty(trim($params['name']))) {
            $errors['name'][] = '姓名不能为空';
        } elseif (mb_strlen(trim($params['name'])) < 2) {
            $errors['name'][] = '姓名长度至少2个字符';
        } elseif (mb_strlen(trim($params['name'])) > 100) {
            $errors['name'][] = '姓名长度不能超过100个字符';
        }

        // 公司名称：选填，长度0~200
        if (mb_strlen($params['company']) > 200) {
            $errors['company'][] = '公司名称长度不能超过200个字符';
        }

        // 邮箱：必填，合法邮箱格式
        if (empty(trim($params['email']))) {
            $errors['email'][] = '邮箱不能为空';
        } elseif (!filter_var(trim($params['email']), FILTER_VALIDATE_EMAIL)) {
            $errors['email'][] = '邮箱格式不正确';
        } elseif (mb_strlen(trim($params['email'])) > 255) {
            $errors['email'][] = '邮箱长度不能超过255个字符';
        }

        // 电话：选填，宽松格式（手机号或固话）
        $phone = trim($params['phone']);
        if (!empty($phone)) {
            // 支持：手机号 13800138000 / 带区号固话 0755-88888888 / 带空格 138 0013 8000
            $phonePattern = '/^1[3-9]\d{9}$|^0\d{2,3}-?\d{7,8}$/';
            if (!preg_match($phonePattern, preg_replace('/\s+/', '', $phone))) {
                $errors['phone'][] = '联系电话格式不正确';
            }
        }

        // 咨询主题：必填，长度2~255
        if (empty(trim($params['subject']))) {
            $errors['subject'][] = '咨询主题不能为空';
        } elseif (mb_strlen(trim($params['subject'])) < 2) {
            $errors['subject'][] = '咨询主题长度至少2个字符';
        } elseif (mb_strlen(trim($params['subject'])) > 255) {
            $errors['subject'][] = '咨询主题长度不能超过255个字符';
        }

        // 留言内容：必填，长度10~2000
        if (empty(trim($params['message']))) {
            $errors['message'][] = '留言内容不能为空';
        } elseif (mb_strlen(trim($params['message'])) < 10) {
            $errors['message'][] = '留言内容不能少于10个字符';
        } elseif (mb_strlen(trim($params['message'])) > 2000) {
            $errors['message'][] = '留言内容不能超过2000个字符';
        }

        return $errors;
    }
}
