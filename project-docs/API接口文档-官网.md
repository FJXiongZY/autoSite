# 大雄科技官网 - API 接口文档

> 文档版本：v1.0  
> 创建日期：2026-03-31  
> 技术栈：ThinkPHP 6.x + MySQL + Redis  
> 基础路径：`/api`

---

## 一、接口列表

| # | 接口 | 方法 | 说明 |
|---|------|------|------|
| 1 | `/api/news/list` | GET | 新闻列表 |
| 2 | `/api/news/detail/{id}` | GET | 新闻详情 |
| 3 | `/api/contact/submit` | POST | 联系表单提交 |
| 4 | `/api/products/list` | GET | 产品列表 |

---

## 二、详细接口规范

---

### 2.1 新闻列表

**请求信息**

```
GET /api/news/list
Content-Type: application/json
```

**请求参数（Query String）**

| 参数名 | 类型 | 必填 | 默认值 | 说明 |
|--------|------|------|--------|------|
| category | string | 否 | 空 | 新闻分类筛选，支持：`news`/`notice`/`industry` |
| page | integer | 否 | 1 | 页码，从1开始 |
| page_size | integer | 否 | 10 | 每页条数，建议范围 1~50 |

**请求示例**

```
GET /api/news/list?category=news&page=1&page_size=10
```

**成功响应（200 OK）**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "list": [
      {
        "id": 1,
        "title": "大雄科技发布新一代智能管理系统",
        "category": "news",
        "category_text": "公司动态",
        "author": "大雄科技",
        "summary": "大雄科技近日正式发布了新一代智能管理系统，该系统采用AI技术...",
        "cover_image": "https://example.com/uploads/news/cover_1.jpg",
        "view_count": 128,
        "is_top": 1,
        "published_at": "2026-03-28 10:00:00",
        "created_at": "2026-03-28 09:55:00"
      }
    ],
    "pagination": {
      "current_page": 1,
      "page_size": 10,
      "total": 42,
      "total_pages": 5
    }
  }
}
```

**响应字段说明**

| 字段 | 类型 | 说明 |
|------|------|------|
| code | integer | 状态码，200=成功 |
| msg | string | 状态消息 |
| data.list | array | 新闻列表 |
| data.pagination | object | 分页信息 |
| data.pagination.current_page | integer | 当前页 |
| data.pagination.page_size | integer | 每页条数 |
| data.pagination.total | integer | 总记录数 |
| data.pagination.total_pages | integer | 总页数 |

**错误响应（异常时）**

```json
{
  "code": 500,
  "msg": "服务器内部错误，请稍后重试",
  "data": null
}
```

**缓存策略**

- Redis缓存，KEY：`news:list:category={category}:page={page}:size={page_size}`
- 缓存时间：5分钟（300秒）
- 列表数据量较大时缓存，详情页按ID独立缓存

---

### 2.2 新闻详情

**请求信息**

```
GET /api/news/detail/{id}
Content-Type: application/json
```

**路径参数**

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| id | integer | 是 | 新闻ID |

**请求示例**

```
GET /api/news/detail/1
```

**成功响应（200 OK）**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 1,
    "title": "大雄科技发布新一代智能管理系统",
    "category": "news",
    "category_text": "公司动态",
    "author": "大雄科技",
    "summary": "大雄科技近日正式发布了新一代智能管理系统，该系统采用AI技术...",
    "content": "<p>大雄科技近日正式发布了新一代智能管理系统...</p>",
    "cover_image": "https://example.com/uploads/news/cover_1.jpg",
    "view_count": 129,
    "is_top": 1,
    "is_published": 1,
    "published_at": "2026-03-28 10:00:00",
    "created_at": "2026-03-28 09:55:00",
    "updated_at": "2026-03-28 10:00:00"
  }
}
```

**错误响应（404）**

```json
{
  "code": 404,
  "msg": "新闻不存在或已下架",
  "data": null
}
```

**缓存策略**

- Redis缓存，KEY：`news:detail:{id}`
- 缓存时间：5分钟（300秒）
- 同时自动更新浏览量

---

### 2.3 联系表单提交

**请求信息**

```
POST /api/contact/submit
Content-Type: application/json
```

**请求参数（Body，JSON）**

| 参数名 | 类型 | 必填 | 验证规则 | 说明 |
|--------|------|------|----------|------|
| name | string | 是 | 长度2~100字符 | 姓名 |
| company | string | 否 | 长度0~200字符 | 公司名称 |
| email | string | 是 | 合法邮箱格式 | 邮箱地址 |
| phone | string | 否 | 手机号或固话格式 | 联系电话 |
| subject | string | 是 | 长度2~255字符 | 咨询主题 |
| message | string | 是 | 长度10~2000字符 | 留言内容 |

**请求示例**

```json
{
  "name": "张先生",
  "company": "深圳市某某公司",
  "email": "zhang@example.com",
  "phone": "13800138000",
  "subject": "产品合作咨询",
  "message": "您好，我们公司对贵司的产品非常感兴趣，希望能进一步了解合作方式..."
}
```

**成功响应（200 OK）**

```json
{
  "code": 200,
  "msg": "提交成功！我们将在24小时内与您联系",
  "data": {
    "id": 1
  }
}
```

**参数验证失败响应（422）**

```json
{
  "code": 422,
  "msg": "参数验证失败",
  "data": {
    "errors": {
      "email": ["邮箱格式不正确"],
      "message": ["留言内容不能少于10个字符"]
    }
  }
}
```

**详细验证错误示例**

```json
{
  "code": 422,
  "msg": "参数验证失败",
  "data": {
    "errors": {
      "name": ["姓名不能为空", "姓名长度至少2个字符"],
      "email": ["邮箱不能为空"],
      "subject": ["咨询主题不能为空"],
      "message": ["留言内容不能少于10个字符"]
    }
  }
}
```

**限流说明**

- 同一IP在1分钟内最多提交3次表单
- 超出限制返回：`{"code": 429, "msg": "提交过于频繁，请稍后再试", "data": null}`

---

### 2.4 产品列表

**请求信息**

```
GET /api/products/list
Content-Type: application/json
```

**请求参数（Query String）**

| 参数名 | 类型 | 必填 | 默认值 | 说明 |
|--------|------|------|--------|------|
| category | string | 否 | 空 | 产品分类筛选 |
| recommend | integer | 否 | 空 | 是否推荐：`1`=仅推荐 |
| page | integer | 否 | 1 | 页码 |
| page_size | integer | 否 | 12 | 每页条数，建议范围 1~50 |

**请求示例**

```
GET /api/products/list?category=software&page=1&page_size=12
GET /api/products/list?recommend=1
```

**成功响应（200 OK）**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "list": [
      {
        "id": 1,
        "name": "大雄智能管理平台",
        "category": "software",
        "category_text": "软件产品",
        "tag": "智能管理,数据分析,云端部署",
        "summary": "面向企业级用户的智能管理解决方案，集成多项AI能力...",
        "cover_image": "https://example.com/uploads/products/cover_1.jpg",
        "images": [
          "https://example.com/uploads/products/img_1_1.jpg",
          "https://example.com/uploads/products/img_1_2.jpg"
        ],
        "price": "9800.00",
        "price_text": "¥9,800.00",
        "unit": "套/年",
        "is_recommend": 1,
        "sort": 100
      }
    ],
    "pagination": {
      "current_page": 1,
      "page_size": 12,
      "total": 18,
      "total_pages": 2
    }
  }
}
```

**响应字段说明**

| 字段 | 类型 | 说明 |
|------|------|------|
| data.list[].images | array | 产品图片列表 |
| data.list[].price_text | string | 格式化价格（带货币符号） |
| data.list[].category_text | string | 分类中文名称 |
| data.pagination | object | 分页信息（同新闻列表） |

---

## 三、通用说明

### 3.1 响应格式规范

所有接口统一返回以下JSON结构：

```json
{
  "code": 200,       // 业务状态码
  "msg": "success",  // 状态消息（供前端展示）
  "data": {}         // 数据体（失败时为null）
}
```

### 3.2 状态码参考

| code | 说明 |
|------|------|
| 200 | 成功 |
| 400 | 请求参数错误 |
| 401 | 未授权（未登录） |
| 403 | 权限不足 |
| 404 | 资源不存在 |
| 422 | 参数验证失败（返回详细错误信息） |
| 429 | 请求过于频繁（限流） |
| 500 | 服务器内部错误 |

### 3.3 通用请求头

| Header | 必填 | 说明 |
|--------|------|------|
| Content-Type | 是 | 固定 `application/json; charset=utf-8` |
| Accept | 否 | 建议 `application/json` |

### 3.4 分页通用格式

所有列表接口返回统一的分页格式：

```json
"pagination": {
  "current_page": 1,
  "page_size": 10,
  "total": 100,
  "total_pages": 10
}
```
