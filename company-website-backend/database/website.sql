-- =============================================
-- 大雄科技官网数据库
-- 数据库版本：v1.0
-- 创建日期：2026-03-31
-- 字符集：utf8mb4
-- =============================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';

-- ---------------------------------------------
-- 1. 新闻表 news
-- ---------------------------------------------
DROP TABLE IF EXISTS `news`;
CREATE TABLE `news` (
  `id`            INT UNSIGNED  NOT NULL  AUTO_INCREMENT  COMMENT '主键ID',
  `title`         VARCHAR(255)  NOT NULL                COMMENT '新闻标题',
  `category`      VARCHAR(50)   NOT NULL  DEFAULT 'news' COMMENT '分类：news-动态|notice-公告|industry-行业',
  `author`        VARCHAR(100)  NOT NULL  DEFAULT ''     COMMENT '作者',
  `summary`       VARCHAR(500)  NOT NULL  DEFAULT ''     COMMENT '摘要/简介',
  `content`       TEXT          NOT NULL                COMMENT '正文内容（HTML）',
  `cover_image`   VARCHAR(500)  NOT NULL  DEFAULT ''     COMMENT '封面图片URL',
  `view_count`    INT UNSIGNED  NOT NULL  DEFAULT 0      COMMENT '浏览次数',
  `is_top`        TINYINT(1)    NOT NULL  DEFAULT 0      COMMENT '是否置顶：0-否 1-是',
  `is_published`  TINYINT(1)    NOT NULL  DEFAULT 1      COMMENT '是否发布：0-草稿 1-已发布',
  `published_at`  DATETIME     NULL                    COMMENT '发布时间',
  `created_at`    DATETIME      NOT NULL  DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at`    DATETIME      NOT NULL  DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_category`     (`category`),
  KEY `idx_published_at`(`published_at`),
  KEY `idx_is_published`(`is_published`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8mb4  COLLATE=utf8mb4_unicode_ci  COMMENT='新闻表';

-- ---------------------------------------------
-- 2. 产品表 products
-- ---------------------------------------------
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id`            INT UNSIGNED  NOT NULL  AUTO_INCREMENT  COMMENT '主键ID',
  `name`          VARCHAR(255)  NOT NULL                COMMENT '产品名称',
  `category`      VARCHAR(50)   NOT NULL  DEFAULT ''     COMMENT '产品分类',
  `tag`           VARCHAR(200)  NOT NULL  DEFAULT ''     COMMENT '产品标签/特点（逗号分隔）',
  `summary`       VARCHAR(500)  NOT NULL  DEFAULT ''     COMMENT '产品简介',
  `description`   TEXT          NOT NULL                COMMENT '详细描述（HTML）',
  `cover_image`   VARCHAR(500)  NOT NULL  DEFAULT ''     COMMENT '封面图片URL',
  `images`        JSON          NULL                    COMMENT '产品图片列表（JSON数组）',
  `price`         DECIMAL(10,2) NOT NULL  DEFAULT 0.00   COMMENT '价格（0表示面议）',
  `unit`          VARCHAR(20)   NOT NULL  DEFAULT '套'   COMMENT '单位',
  `stock`         INT           NOT NULL  DEFAULT 0      COMMENT '库存数量',
  `is_recommend`  TINYINT(1)   NOT NULL  DEFAULT 0      COMMENT '是否推荐：0-否 1-是',
  `is_published`  TINYINT(1)   NOT NULL  DEFAULT 1      COMMENT '是否发布',
  `sort`          INT UNSIGNED  NOT NULL  DEFAULT 0      COMMENT '排序（越大越靠前）',
  `created_at`    DATETIME      NOT NULL  DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at`    DATETIME      NOT NULL  DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_category`     (`category`),
  KEY `idx_is_recommend` (`is_recommend`),
  KEY `idx_is_published` (`is_published`),
  KEY `idx_sort`         (`sort`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8mb4  COLLATE=utf8mb4_unicode_ci  COMMENT='产品表';

-- ---------------------------------------------
-- 3. 联系表单表 contact_form
-- ---------------------------------------------
DROP TABLE IF EXISTS `contact_form`;
CREATE TABLE `contact_form` (
  `id`            INT UNSIGNED  NOT NULL  AUTO_INCREMENT  COMMENT '主键ID',
  `name`          VARCHAR(100)  NOT NULL                COMMENT '姓名',
  `company`       VARCHAR(200)  NOT NULL  DEFAULT ''     COMMENT '公司名称',
  `email`         VARCHAR(255)  NOT NULL                COMMENT '邮箱地址',
  `phone`         VARCHAR(50)   NOT NULL  DEFAULT ''     COMMENT '联系电话',
  `subject`       VARCHAR(255)  NOT NULL  DEFAULT ''     COMMENT '咨询主题',
  `message`       TEXT          NOT NULL                COMMENT '留言内容',
  `source`        VARCHAR(50)   NOT NULL  DEFAULT 'website' COMMENT '来源',
  `ip_address`    VARCHAR(45)   NOT NULL  DEFAULT ''     COMMENT 'IP地址（支持IPv6）',
  `user_agent`    VARCHAR(500)  NOT NULL  DEFAULT ''     COMMENT '浏览器UserAgent',
  `status`        TINYINT       NOT NULL  DEFAULT 0      COMMENT '处理状态：0-待处理 1-已回复 2-已关闭',
  `admin_note`    TEXT          NULL                    COMMENT '管理员备注',
  `replied_at`    DATETIME     NULL                    COMMENT '回复时间',
  `created_at`    DATETIME      NOT NULL  DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  `updated_at`    DATETIME      NOT NULL  DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_status`     (`status`),
  KEY `idx_email`      (`email`),
  KEY `idx_created_at`(`created_at`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8mb4  COLLATE=utf8mb4_unicode_ci  COMMENT='联系表单表';

-- ---------------------------------------------
-- 4. 初始数据：新闻（6条）
-- ---------------------------------------------
INSERT INTO `news` (`id`, `title`, `category`, `author`, `summary`, `content`, `cover_image`, `view_count`, `is_top`, `is_published`, `published_at`, `created_at`, `updated_at`) VALUES
(
  1,
  '大雄科技发布新一代智能管理系统，领跑企业数字化转型',
  'news',
  '大雄科技',
  '大雄科技近日正式发布了新一代智能管理系统，该系统深度融合人工智能与大数据技术，为企业用户提供全方位的数字化管理解决方案。',
  '<p>大雄科技近日正式发布了新一代智能管理系统，该系统深度融合人工智能与大数据技术，为企业用户提供全方位的数字化管理解决方案。</p><p>本次发布的新系统具备以下核心亮点：</p><ul><li><strong>AI智能分析</strong>：内置行业领先的自然语言处理引擎，自动生成经营分析报告</li><li><strong>实时数据看板</strong>：毫秒级数据刷新，支持多维度自定义报表</li><li><strong>移动端适配</strong>：原生支持iOS/Android，随时随地掌控企业动态</li><li><strong>开放API接口</strong>：轻松对接现有ERP、CRM等第三方系统</li></ul><p>目前已有超过500家企业率先体验新系统，用户满意度高达98.6%。</p>',
  '/uploads/news/cover_1.jpg',
  128,
  1,
  1,
  '2026-03-28 10:00:00',
  '2026-03-28 09:55:00',
  '2026-03-28 10:00:00'
),
(
  2,
  '大雄科技与华为云达成战略合作，共建企业云服务生态',
  'news',
  '大雄科技',
  '大雄科技与华为云正式签署战略合作协议，双方将在云计算、人工智能等领域展开深度合作，共同打造企业级云服务解决方案。',
  '<p>大雄科技与华为云正式签署战略合作协议，双方将在云计算、人工智能等领域展开深度合作，共同打造企业级云服务解决方案。</p><p>根据协议内容，双方将围绕以下方向开展合作：</p><ul><li>共建企业级云计算基础设施</li><li>联合开发基于昇腾AI芯片的智能应用</li><li>打造行业领先的SaaS产品矩阵</li><li>携手拓展企业数字化转型市场</li></ul><p>此次合作标志着大雄科技在云服务领域迈出了重要一步，将为广大企业客户提供更加优质、高效的服务体验。</p>',
  '/uploads/news/cover_2.jpg',
  96,
  0,
  1,
  '2026-03-25 14:00:00',
  '2026-03-25 13:50:00',
  '2026-03-25 14:00:00'
),
(
  3,
  '关于清明节放假安排的通知',
  'notice',
  '行政人事部',
  '根据国家法定节假日安排，结合公司实际情况，现将2026年清明节放假安排通知如下，请各部门知悉。',
  '<p>根据国家法定节假日安排，结合公司实际情况，现将2026年清明节放假安排通知如下：</p><p><strong>放假时间：</strong>2026年4月4日（周六）至4月6日（周一），共3天。</p><p><strong>调休安排：</strong>4月3日（周五）正常上班。</p><p><strong>值班安排：</strong>节假日期间，公司将安排值班人员，如有紧急事宜请联系值班热线：400-888-8888。</p><p>祝全体员工清明节安康！</p>',
  '/uploads/news/cover_3.jpg',
  245,
  0,
  1,
  '2026-03-20 09:00:00',
  '2026-03-20 08:55:00',
  '2026-03-20 09:00:00'
),
(
  4,
  '大雄科技荣获"2025年度最佳企业服务商"称号',
  'news',
  '大雄科技',
  '在2025年度企业服务行业峰会上，大雄科技凭借卓越的产品力和优质的服务体验，荣获"年度最佳企业服务商"大奖。',
  '<p>在2025年度企业服务行业峰会上，大雄科技凭借卓越的产品力和优质的服务体验，从数百家参评企业中脱颖而出，荣获"年度最佳企业服务商"大奖。</p><p>本次评选由行业协会、权威媒体及资深用户共同参与评审，评审维度涵盖产品创新、客户服务、市场影响力等多个方面。大雄科技能够在激烈竞争中斩获殊荣，充分体现了行业及用户对公司的高度认可。</p><p>大雄科技CEO张明表示："这份荣誉是激励也是责任。未来，我们将继续深耕企业服务领域，以客户成功为导向，不断推出更加优质的产品和解决方案。"</p>',
  '/uploads/news/cover_4.jpg',
  178,
  0,
  1,
  '2026-03-18 16:00:00',
  '2026-03-18 15:50:00',
  '2026-03-18 16:00:00'
),
(
  5,
  '2026年企业数字化转型趋势白皮书正式发布',
  'industry',
  '大雄科技研究院',
  '大雄科技研究院联合多位行业专家，共同发布《2026年企业数字化转型趋势白皮书》，全面解读企业数字化转型的新方向与新机遇。',
  '<p>大雄科技研究院联合多位行业专家，共同发布《2026年企业数字化转型趋势白皮书》，全面解读企业数字化转型的新方向与新机遇。</p><p>白皮书核心观点：</p><ul><li><strong>AI原生应用爆发</strong>：AI将从"辅助工具"升级为"核心引擎"，80%的企业应用将内置AI能力</li><li><strong>数据治理成为刚需</strong>：企业数据资产化、数据合规将成为数字化转型的基础工程</li><li><strong>混合云成主流架构</strong>：多云协同、边缘计算将重塑企业IT基础设施</li><li><strong>低代码加速普及</strong>：业务人员自主开发将成为可能，企业IT响应速度大幅提升</li><li><strong>安全内生</strong>：网络安全从"边界防护"向"零信任"架构全面演进</li></ul><p>完整白皮书可前往官网资料中心下载。</p>',
  '/uploads/news/cover_5.jpg',
  312,
  0,
  1,
  '2026-03-15 10:00:00',
  '2026-03-15 09:30:00',
  '2026-03-15 10:00:00'
),
(
  6,
  '大雄科技成功举办首届生态伙伴大会',
  'news',
  '大雄科技',
  '大雄科技首届生态伙伴大会在深圳成功举办，来自全国各地的300余名合作伙伴代表齐聚一堂，共同探讨企业服务生态建设新蓝图。',
  '<p>大雄科技首届生态伙伴大会于3月10日在深圳成功举办，来自全国各地的300余名合作伙伴代表齐聚一堂，共同探讨企业服务生态建设新蓝图。</p><p>大会以"开放·协同·共赢"为主题，设置了主题演讲、圆桌对话、案例分享等多个环节。大雄科技与多家生态伙伴现场签署了战略合作协议，共同发布了"百城万企"赋能计划。</p><p>大会还揭晓了2025年度优秀合作伙伴榜单，20家企业凭借突出的市场表现荣获表彰。未来，大雄科技将继续秉持开放合作理念，与生态伙伴携手共进，共创企业服务新价值。</p>',
  '/uploads/news/cover_6.jpg',
  89,
  0,
  1,
  '2026-03-10 18:00:00',
  '2026-03-10 17:30:00',
  '2026-03-10 18:00:00'
);

-- ---------------------------------------------
-- 5. 初始数据：产品（6条）
-- ---------------------------------------------
INSERT INTO `products` (`id`, `name`, `category`, `tag`, `summary`, `description`, `cover_image`, `images`, `price`, `unit`, `stock`, `is_recommend`, `is_published`, `sort`, `created_at`, `updated_at`) VALUES
(
  1,
  '大雄智能管理平台',
  'software',
  '智能管理,数据分析,云端部署,移动办公',
  '面向企业级用户的智能管理解决方案，深度集成AI数据分析引擎，支持多端协同，助力企业实现精细化运营管理。',
  '<p>大雄智能管理平台是公司核心产品，采用微服务架构设计，支持私有云、公有云、混合云多种部署方式。</p><h3>核心功能</h3><ul><li>智能数据看板：实时汇总企业经营数据，支持自定义配置</li><li>流程自动化引擎：拖拽式流程设计，告别重复劳动</li><li>智能预警系统：基于AI的风险预测，提前规避经营风险</li><li>权限精细管控：角色-部门-数据域多维度权限体系</li><li>开放API中心：200+标准化接口，无缝对接各类业务系统</li></ul><h3>适用场景</h3><p>制造业、零售业、服务业等各类中大型企业的数字化管理需求。</p>',
  '/uploads/products/cover_1.jpg',
  '["/uploads/products/img_1_1.jpg","/uploads/products/img_1_2.jpg","/uploads/products/img_1_3.jpg"]',
  9800.00,
  '套/年',
  999,
  1,
  1,
  100,
  '2026-01-15 10:00:00',
  '2026-03-20 15:30:00'
),
(
  2,
  '大雄CRM客户管理系统',
  'software',
  '客户管理,营销自动化,销售漏斗,数据洞察',
  '全链路客户关系管理平台，从获客到转化到留存，完整记录客户生命周期，助力企业提升销售业绩与客户满意度。',
  '<p>大雄CRM客户管理系统是一站式营销与客户管理平台，帮助企业实现从潜客获取到客户运营的全流程数字化。</p><h3>核心功能</h3><ul><li>全渠道线索管理：网站、公众号、电话等多渠道线索自动归集</li><li>智能销售跟进：自动提醒、跟进记录、销售漏斗可视化</li><li>营销自动化：邮件、短信、微信多渠道精准触达</li><li>客户画像分析：多维度标签体系，精准识别高价值客户</li><li>数据驾驶舱：销售业绩实时追踪，团队排名一目了然</li></ul>',
  '/uploads/products/cover_2.jpg',
  '["/uploads/products/img_2_1.jpg","/uploads/products/img_2_2.jpg"]',
  6800.00,
  '套/年',
  999,
  1,
  1,
  90,
  '2026-01-15 10:05:00',
  '2026-03-18 14:20:00'
),
(
  3,
  '大雄云盘企业版',
  'software',
  '企业云盘,文件协作,权限管理,知识库',
  '安全可靠的企业级文件存储与协作平台，支持大文件秒传、版本管理、细粒度权限控制，让团队协作更高效。',
  '<p>大雄云盘企业版是专为企业打造的智能文件管理平台，满足企业文件存储、共享、协作等核心需求。</p><h3>核心功能</h3><ul><li>超大存储空间：支持单文件100GB超大文件极速上传</li><li>智能版本管理：文件修改自动留存版本，随时回溯历史</li><li>精细权限控制：文件夹级权限设置，保障数据安全</li><li>团队知识库：支持Markdown编辑器，构建企业知识体系</li><li>高效文件检索：全文内容搜索，快速定位目标文件</li></ul><h3>数据安全</h3><p>采用AES-256加密存储，支持私有化部署，数据完全自主可控。</p>',
  '/uploads/products/cover_3.jpg',
  '["/uploads/products/img_3_1.jpg","/uploads/products/img_3_2.jpg"]',
  2980.00,
  '人/年',
  999,
  1,
  1,
  85,
  '2026-01-16 11:00:00',
  '2026-03-15 10:10:00'
),
(
  4,
  '大雄智能客服机器人',
  'software',
  'AI客服,智能问答,多轮对话,7x24在线',
  '基于大语言模型的智能客服系统，支持多轮对话、意图识别、情感分析，7×24小时在线，显著降低人工客服压力。',
  '<p>大雄智能客服机器人运用前沿的自然语言处理技术，为企业提供智能化的客户服务解决方案。</p><h3>核心能力</h3><ul><li>自然语言理解：准确识别用户意图，支持复杂多轮对话</li><li>知识库问答：基于企业知识库的智能问答，准确率达95%+</li><li>人工坐席协同：复杂问题无缝转接人工，服务全程可追溯</li><li>多渠道接入：网站、APP、微信公众号、企业微信全渠道覆盖</li><li>数据洞察分析：用户咨询热点分析，辅助业务决策</li></ul>',
  '/uploads/products/cover_4.jpg',
  '["/uploads/products/img_4_1.jpg","/uploads/products/img_4_2.jpg","/uploads/products/img_4_3.jpg"]',
  0.00,
  '套/年',
  999,
  1,
  1,
  80,
  '2026-01-20 09:30:00',
  '2026-03-10 16:45:00'
),
(
  5,
  '大雄数据分析中台',
  'software',
  'BI报表,数据可视化,ETL,自助分析',
  '企业级BI与数据分析平台，拖拽式报表设计，自助式数据分析，让数据驱动决策成为企业核心竞争力。',
  '<p>大雄数据分析中台是企业级商业智能平台，帮助企业打通数据孤岛，释放数据价值。</p><h3>核心功能</h3><ul><li>可视化报表设计：拖拽式操作，无需编码即可制作专业报表</li><li>多数据源支持：MySQL、PostgreSQL、API、Excel等数十种数据源</li><li>实时数据大屏：超大屏展示，支持轮播与自动刷新</li><li>自助数据分析：业务人员自主取数，降低对IT的依赖</li><li>智能数据挖掘：内置多种机器学习算法，发现数据隐藏规律</li></ul>',
  '/uploads/products/cover_5.jpg',
  '["/uploads/products/img_5_1.jpg","/uploads/products/img_5_2.jpg"]',
  12800.00,
  '套/年',
  999,
  0,
  1,
  75,
  '2026-02-01 10:00:00',
  '2026-03-08 11:20:00'
),
(
  6,
  '大雄移动办公套件',
  'software',
  '移动办公,考勤打卡,审批流,企业通讯',
  '一站式移动办公平台，整合考勤打卡、审批流程、内部通讯等常用办公场景，手机端即可完成所有办公操作。',
  '<p>大雄移动办公套件是面向现代企业的移动办公解决方案，让办公不受时间和空间限制。</p><h3>核心模块</h3><ul><li>智能考勤打卡：GPS定位+人脸识别，考勤数据自动汇总</li><li>灵活审批流：自定义审批模板，支持会签、加签、驳回</li><li>企业IM通讯：组织架构同步、群组沟通、工作消息分类</li><li>企业公告：Push推送确保信息必达，已读回执可追踪</li><li>日程管理：团队日程共享，会议邀请自动同步日历</li></ul><h3>产品亮点</h3><p>极简操作体验，5分钟即可完成全员部署，零培训成本。</p>',
  '/uploads/products/cover_6.jpg',
  '["/uploads/products/img_6_1.jpg","/uploads/products/img_6_2.jpg","/uploads/products/img_6_3.jpg"]',
  3980.00,
  '人/年',
  999,
  0,
  1,
  70,
  '2026-02-10 14:00:00',
  '2026-03-05 09:55:00'
);

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================
-- 执行说明：
-- 1. 建议使用专用数据库用户连接
-- 2. 首次执行前请确认数据库字符集配置为 utf8mb4
-- 3. 如需重置数据，执行前先执行 DROP TABLE 语句
-- 4. 导入完成后检查各表记录数是否正确
-- =============================================
