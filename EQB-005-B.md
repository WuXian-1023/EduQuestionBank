一、设计文档基本信息
文档属性内容文档编号EQB-005-B文档名称基础教育数据模型及数据库表结构详细设计文档版本V1.0所属项目EduQuestionBank所属阶段第一阶段 · 数据库详细设计上级文档EQB-005-A需求依据EQB-BASELINE-001关联决策Q06、Q07、Q08、Q09、Q10、Q13、Q14、Q27数据库SQLite建议最低SQLite版本3.37.0设计对象14类基础业务数据本轮设计数据表18张文档状态🟡 详细设计稿建表SQL已编写实际数据库测试尚未执行
本轮提供完整的数据模型、字段设计、关联关系、建表SQL和独立验收脚本。当前会话未提供文件写入及数据库执行工具，因此以下内容以可直接保存的设计文档和代码形式交付，尚未创建本地数据库文件。

二、基础教育数据总体设计目标
2.1 设计目标
根据已经确认的项目需求，基础教育数据模型需要满足以下目标。
编号设计目标BG-01支持小学、初中、高中及其他扩展学段BG-02支持数学、语文、英语、物理、化学等多个学科BG-03支持不同学段拥有不同的年级结构BG-04支持同一学科存在多个教材版本BG-05支持同一教材版本的不同修订版本BG-06支持上册、下册、全一册及自定义册别BG-07支持多级教材章节目录BG-08支持独立于教材目录的知识点体系BG-09支持不同教材版本共享知识点BG-10支持一个章节对应多个知识点BG-11支持一个知识点关联多个章节BG-12支持作答类型、业务题型及内容特征分离BG-13支持自定义难度等级BG-14支持多标签及标签分类BG-15支持统一管理题目来源BG-16支持基础数据启用、停用及排序BG-17防止跨教材、跨学科的错误数据关联BG-18保护已有题目、历史版本及试卷快照
2.2 设计中的重要扩展原则
虽然第一版软件优先服务于初中数学教学，但数据库底层需要具备多学段、多学科扩展能力。
例如，未来可以形成以下题库结构。
<TEXT>教育题库
│
├── 小学
│   ├── 数学
│   ├── 语文
│   └── 英语
│
├── 初中
│   ├── 数学
│   ├── 语文
│   ├── 英语
│   ├── 物理
│   ├── 化学
│   ├── 生物
│   ├── 历史
│   ├── 地理
│   └── 道德与法治
│
├── 高中
│   ├── 数学
│   ├── 语文
│   ├── 英语
│   ├── 物理
│   └── 其他学科
│
└── 自定义学段
    └── 自定义学科
第一版可以只初始化用户实际需要的基础数据，其余学段、学科及教材允许后续添加。

三、本轮正式候选数据表清单
为避免与前期T01～T64候选编号发生混淆，本轮采用独立的 B01～B18 设计编号。
待EQB-005-J最终数据库汇总时，再统一确定所有正式数据库表编号。
3.1 数据表清单
编号数据表名称中文名称类型B01education_stages学段表实体表B02subjects学科表实体表B03stage_subjects学段学科关联表关联表B04grades年级表实体表B05textbook_editions教材版本表实体表B06textbook_volumes教材册别表实体表B07textbooks教材表实体表B08chapters章节目录表树形实体表B09knowledge_points知识点表树形实体表B10chapter_knowledge_points章节知识点关联表关联表B11answer_types作答类型表实体表B12question_types业务题型表实体表B13content_features内容特征表实体表B14difficulty_levels难度等级表实体表B15tag_categories标签分类表实体表B16tags标签表实体表B17source_types来源类型表实体表B18sources题目来源表实体表合计18张数据表16张实体表、2张关联表
3.2 数据表逻辑分组
数据分组数据表编号数量学段及学科体系B01～B044教材管理体系B05～B073章节及知识点体系B08～B103题型及难度体系B11～B144标签管理体系B15～B162来源管理体系B17～B182合计18

四、基础教育数据总体ER关系图
4.1 教材、章节及知识点核心关系
#mermaid-1797384973479{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;fill:#333;}#mermaid-1797384973479 .error-icon{fill:#552222;}#mermaid-1797384973479 .error-text{fill:#552222;stroke:#552222;}#mermaid-1797384973479 .edge-thickness-normal{stroke-width:1px;}#mermaid-1797384973479 .edge-thickness-thick{stroke-width:3.5px;}#mermaid-1797384973479 .edge-pattern-solid{stroke-dasharray:0;}#mermaid-1797384973479 .edge-thickness-invisible{stroke-width:0;fill:none;}#mermaid-1797384973479 .edge-pattern-dashed{stroke-dasharray:3;}#mermaid-1797384973479 .edge-pattern-dotted{stroke-dasharray:2;}#mermaid-1797384973479 .marker{fill:#333333;stroke:#333333;}#mermaid-1797384973479 .marker.cross{stroke:#333333;}#mermaid-1797384973479 svg{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;}#mermaid-1797384973479 p{margin:0;}#mermaid-1797384973479 .entityBox{fill:#ECECFF;stroke:#9370DB;}#mermaid-1797384973479 .attributeBoxOdd{fill:#ffffff;stroke:#9370DB;}#mermaid-1797384973479 .attributeBoxEven{fill:#f2f2f2;stroke:#9370DB;}#mermaid-1797384973479 .relationshipLabelBox{fill:hsl(80, 100%, 96.2745098039%);opacity:0.7;background-color:hsl(80, 100%, 96.2745098039%);}#mermaid-1797384973479 .relationshipLabelBox rect{opacity:0.5;}#mermaid-1797384973479 .relationshipLine{stroke:#333333;}#mermaid-1797384973479 .entityTitleText{text-anchor:middle;font-size:18px;fill:#333;}#mermaid-1797384973479 #MD_PARENT_START{fill:#f5f5f5!important;stroke:#333333!important;stroke-width:1;}#mermaid-1797384973479 #MD_PARENT_END{fill:#f5f5f5!important;stroke:#333333!important;stroke-width:1;}#mermaid-1797384973479 :root{--mermaid-font-family:"trebuchet ms",verdana,arial,sans-serif;}education_stagesgradesstage_subjectssubjectstextbookstextbook_editionstextbook_volumeschaptersknowledge_pointschapter_knowledge_pointsquestion_typestag_categoriestagssource_typessources包含年级开设学科所属学段适用学段学科适用年级教材版本教材册别包含章节父子章节所属学科父子知识点关联知识点关联章节业务题型标签分类来源分类关联教材
4.2 基础数据与未来题目数据的关联
#mermaid-1797384973486{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;fill:#333;}#mermaid-1797384973486 .error-icon{fill:#552222;}#mermaid-1797384973486 .error-text{fill:#552222;stroke:#552222;}#mermaid-1797384973486 .edge-thickness-normal{stroke-width:1px;}#mermaid-1797384973486 .edge-thickness-thick{stroke-width:3.5px;}#mermaid-1797384973486 .edge-pattern-solid{stroke-dasharray:0;}#mermaid-1797384973486 .edge-thickness-invisible{stroke-width:0;fill:none;}#mermaid-1797384973486 .edge-pattern-dashed{stroke-dasharray:3;}#mermaid-1797384973486 .edge-pattern-dotted{stroke-dasharray:2;}#mermaid-1797384973486 .marker{fill:#333333;stroke:#333333;}#mermaid-1797384973486 .marker.cross{stroke:#333333;}#mermaid-1797384973486 svg{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;}#mermaid-1797384973486 p{margin:0;}#mermaid-1797384973486 .label{font-family:"trebuchet ms",verdana,arial,sans-serif;color:#333;}#mermaid-1797384973486 .cluster-label text{fill:#333;}#mermaid-1797384973486 .cluster-label span{color:#333;}#mermaid-1797384973486 .cluster-label span p{background-color:transparent;}#mermaid-1797384973486 .label text,#mermaid-1797384973486 span{fill:#333;color:#333;}#mermaid-1797384973486 .node rect,#mermaid-1797384973486 .node circle,#mermaid-1797384973486 .node ellipse,#mermaid-1797384973486 .node polygon,#mermaid-1797384973486 .node path{fill:#ECECFF;stroke:#9370DB;stroke-width:1px;}#mermaid-1797384973486 .rough-node .label text,#mermaid-1797384973486 .node .label text,#mermaid-1797384973486 .image-shape .label,#mermaid-1797384973486 .icon-shape .label{text-anchor:middle;}#mermaid-1797384973486 .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#mermaid-1797384973486 .rough-node .label,#mermaid-1797384973486 .node .label,#mermaid-1797384973486 .image-shape .label,#mermaid-1797384973486 .icon-shape .label{text-align:center;}#mermaid-1797384973486 .node.clickable{cursor:pointer;}#mermaid-1797384973486 .root .anchor path{fill:#333333!important;stroke-width:0;stroke:#333333;}#mermaid-1797384973486 .arrowheadPath{fill:#333333;}#mermaid-1797384973486 .edgePath .path{stroke:#333333;stroke-width:2.0px;}#mermaid-1797384973486 .flowchart-link{stroke:#333333;fill:none;}#mermaid-1797384973486 .edgeLabel{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384973486 .edgeLabel p{background-color:rgba(232,232,232, 0.8);}#mermaid-1797384973486 .edgeLabel rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384973486 .labelBkg{background-color:rgba(232, 232, 232, 0.5);}#mermaid-1797384973486 .cluster rect{fill:#ffffde;stroke:#aaaa33;stroke-width:1px;}#mermaid-1797384973486 .cluster text{fill:#333;}#mermaid-1797384973486 .cluster span{color:#333;}#mermaid-1797384973486 div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:12px;background:hsl(80, 100%, 96.2745098039%);border:1px solid #aaaa33;border-radius:2px;pointer-events:none;z-index:100;}#mermaid-1797384973486 .flowchartTitleText{text-anchor:middle;font-size:18px;fill:#333;}#mermaid-1797384973486 rect.text{fill:none;stroke-width:0;}#mermaid-1797384973486 .icon-shape,#mermaid-1797384973486 .image-shape{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384973486 .icon-shape p,#mermaid-1797384973486 .image-shape p{background-color:rgba(232,232,232, 0.8);padding:2px;}#mermaid-1797384973486 .icon-shape rect,#mermaid-1797384973486 .image-shape rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384973486 :root{--mermaid-font-family:"trebuchet ms",verdana,arial,sans-serif;}题目正式版本学科一个主章节多个关联章节多个知识点作答类型业务题型多个内容特征难度等级多个标签题目来源教材年级教材版本册别学段所属学科标签分类来源类型
其中题目正式版本及相应的多对多关联表，将在EQB-005-C和EQB-005-E中正式设计。

五、统一字段及约束规范
5.1 公共字段数据字典
为减少数据字典重复内容，以下公共字段统一定义一次。
后续各表采用对应公共字段组合，并补充专属字段。
字段名称SQLite类型非空默认值中文含义idTEXT是应用生成全局唯一UUIDcodeTEXT是—稳定业务编码nameTEXT是—显示名称sort_orderINTEGER是0排列顺序is_enabledINTEGER是1是否启用created_atINTEGER是应用提供创建时间updated_atINTEGER是应用提供最后修改时间
具体表实际包含哪些公共字段，以本节后面的完整建表SQL为准。
公共字段组合
组合包含字段P1id、code、name、sort_order、is_enabled、created_at、updated_atP2id、name、sort_order、is_enabled、created_at、updated_atP3id、name、is_enabled、created_at、updated_atP4is_enabled、created_at、updated_at
5.2 主键设计
正式实体表建议统一使用UUID作为内部主键。
例如：
<TEXT>550e8400-e29b-41d4-a716-446655440000
在TypeScript中，可以使用运行环境提供的UUID生成能力。
<TYPESCRIPT>const id = crypto.randomUUID()
主要用于支持：

不同电脑之间的题库交换。
多个独立题库之间的数据合并。
独立备份中的选择性恢复。
历史版本对应的原始数据追踪。
降低不同题库合并时的主键冲突概率。

两张关联表采用复合主键，避免重复建立相同关联。
数据库通过长度约束检查实体ID，UUID格式的完整合法性由应用层统一验证。
5.3 业务编码设计
业务编码与UUID分别承担不同用途。
数据类型业务编码示例小学PRIMARY初中JUNIOR高中SENIOR数学MATH语文CHINESE物理PHYSICS七年级G07八年级G08九年级G09上册VOLUME_1下册VOLUME_2全一册FULL单项选择SINGLE_CHOICE多项选择MULTIPLE_CHOICE
内部关联始终使用UUID。
普通用户在新增基础数据时，系统可以自动生成业务编码，避免要求教师频繁填写技术字段。
5.4 时间字段设计
所有业务时间统一采用UTC毫秒时间戳。
<TYPESCRIPT>const timestamp = Date.now()
数据库存储整数，界面根据电脑本地时区转换显示。
所有更新语句需要同步维护 updated_at。
5.5 启用与停用规则
is_enabled含义0已停用1正常启用
停用数据的业务处理规则如下。
使用场景已停用数据的处理方式新建题目默认不提供选择编辑已有题目显示原有关联及停用标记查看已有题目正常显示搜索已有题目允许筛选历史关联历史版本正常显示已保存试卷正常显示统计分析允许纳入统计数据恢复允许恢复原有关联
启用状态的业务判断由应用服务层负责。
数据库外键负责保证引用数据存在。

六、第一组数据表设计——学段、学科及年级
B01　education_stages 学段表
6.1.1 数据表用途
保存教育学段基础信息。
6.1.2 字段设计
采用公共字段组合P1。
字段类型约束idTEXT主键codeTEXT全局唯一nameTEXT非空sort_orderINTEGER大于等于0is_enabledINTEGER0或1created_atINTEGER非空updated_atINTEGER不早于创建时间
6.1.3 初始化数据示例
codenamesort_orderPRIMARY小学10JUNIOR初中20SENIOR高中30
初始化数据允许后续扩充。
6.1.4 删除规则
当学段已经关联年级或学科时，禁止直接物理删除。
用户可以将该学段停用。

B02　subjects 学科表
6.2.1 数据表用途
统一保存全部学科。
数学可以同时应用于小学、初中及高中，不需要分别建立三条数学学科记录。
6.2.2 字段设计
采用公共字段组合P1，code全局唯一。
6.2.3 初始化数据示例
codenamesort_orderMATH数学10CHINESE语文20ENGLISH英语30PHYSICS物理40CHEMISTRY化学50BIOLOGY生物60HISTORY历史70GEOGRAPHY地理80MORAL_LAW道德与法治90
6.2.4 关联范围

学段学科关联。
教材适用学科。
知识点。
业务题型。
后续正式题目。
后续正式试卷。


B03　stage_subjects 学段学科关联表
6.3.1 为什么需要独立关联表
同一个学段拥有多个学科，同一个学科也可以出现在多个学段。
这属于标准的多对多关系。
<TEXT>小学 ────┬── 数学
         ├── 语文
         └── 英语

初中 ────┬── 数学
         ├── 语文
         ├── 英语
         ├── 物理
         └── 化学

高中 ────┬── 数学
         ├── 语文
         ├── 英语
         ├── 物理
         └── 化学
6.3.2 字段设计
字段类型非空说明stage_idTEXT是学段IDsubject_idTEXT是学科IDis_enabledINTEGER是是否启用created_atINTEGER是创建时间updated_atINTEGER是修改时间
6.3.3 主键设计
<SQL>PRIMARY KEY (stage_id, subject_id)
同一个学段不能重复关联同一个学科。
6.3.4 示例数据
学段学科状态小学数学启用初中数学启用初中物理启用初中化学启用高中数学启用

B04　grades 年级表
6.4.1 数据表用途
保存每个学段下的年级信息。
6.4.2 字段设计
采用公共字段组合P1，并增加以下字段。
字段类型非空外键stage_idTEXT是education_stages.id
6.4.3 唯一约束
<SQL>UNIQUE (stage_id, code)
同一学段的年级编码必须唯一。
另外增加复合唯一约束。
<SQL>UNIQUE (stage_id, id)
用于后续教材表建立复合外键，保证教材所选择的年级确实属于对应学段。
6.4.4 初始化数据示例
学段code年级名称排序小学G01一年级10小学G02二年级20小学G03三年级30小学G04四年级40小学G05五年级50小学G06六年级60初中G07七年级70初中G08八年级80初中G09九年级90高中G10高一年级100高中G11高二年级110高中G12高三年级120
排序值预留间隔，方便以后插入其他年级或自定义学习阶段。

七、第二组数据表设计——教材管理体系
教材管理是整个题库分类体系的重要基础。
7.1 教材逻辑结构
一册完整教材由以下信息共同构成。
<TEXT>学段
  ↓
学科
  ↓
年级
  ↓
教材版本及修订版本
  ↓
教材册别
  ↓
实际教材
  ↓
章节目录
例如：
<TEXT>初中
└── 数学
    └── 九年级
        ├── 人教版
        │   ├── 上册
        │   └── 下册
        ├── 北师大版
        │   ├── 上册
        │   └── 下册
        └── 苏科版
            ├── 上册
            └── 下册
不同教材版本拥有各自独立的章节目录。

B05　textbook_editions 教材版本表
7.2.1 数据表用途
统一管理教材版本、出版社及教材修订信息。
7.2.2 字段设计
采用公共字段组合P1，并增加以下字段。
字段类型非空默认值说明publisherTEXT否NULL出版社revision_labelTEXT否NULL修订版本说明
7.2.3 示例数据
codenamepublisherrevision_labelPEP_A人教版人民教育出版社示例版本APEP_B人教版人民教育出版社示例版本BBNU_A北师大版北京师范大学出版社示例版本AJS_A苏科版江苏凤凰科学技术出版社示例版本A
以上为数据结构示例，正式教材版本及修订年份需要依据实际教材信息初始化。
7.2.4 教材修订处理原则
如果教材发生重大修订，可以增加新的教材版本记录。
<TEXT>人教版数学
│
├── 旧修订版本
│   ├── 七年级上册
│   ├── 七年级下册
│   └── 原有章节
│
└── 新修订版本
    ├── 七年级上册
    ├── 七年级下册
    └── 新版章节
这样可以同时管理旧教材题目及新教材题目。

B06　textbook_volumes 教材册别表
7.3.1 数据表用途
统一管理教材的册别。
采用公共字段组合P1，code全局唯一。
7.3.2 初始化数据示例
codenamesort_orderVOLUME_1上册10VOLUME_2下册20FULL全一册30REQUIRED_1必修第一册40REQUIRED_2必修第二册50OPTIONAL_1选择性必修第一册60
允许用户根据实际教材情况增加其他册别。

B07　textbooks 教材表
7.4.1 数据表用途
保存实际使用的每一册教材。
这是学段、学科、年级、教材版本及册别之间的核心组合表。
7.4.2 完整字段设计
字段名称数据类型非空说明idTEXT是教材UUIDcodeTEXT是教材业务编码nameTEXT是教材显示名称stage_idTEXT是学段IDsubject_idTEXT是学科IDgrade_idTEXT是年级IDedition_idTEXT是教材版本IDvolume_idTEXT是册别IDisbnTEXT否ISBNsort_orderINTEGER是排列顺序is_enabledINTEGER是是否启用created_atINTEGER是创建时间updated_atINTEGER是修改时间
7.4.3 核心唯一约束
<SQL>UNIQUE (
    grade_id,
    subject_id,
    edition_id,
    volume_id
)
按照本轮建议的数据模型，同一个年级、学科、教材修订版本及册别组合只建立一条教材记录。
7.4.4 数据完整性约束
采用以下两组复合外键。
<SQL>FOREIGN KEY (stage_id, subject_id)
REFERENCES stage_subjects(stage_id, subject_id)
<SQL>FOREIGN KEY (stage_id, grade_id)
REFERENCES grades(stage_id, id)
由此可以防止以下错误数据。
学段学科年级是否允许初中数学七年级✅初中数学九年级✅高中数学高一年级✅初中数学小学三年级❌小学数学九年级❌未建立学段学科关联任意学科任意年级❌
7.4.5 教材数据示例
学段学科年级教材版本册别初中数学七年级人教版A上册初中数学七年级人教版A下册初中数学八年级人教版A上册初中数学九年级人教版A上册初中数学九年级北师大版A上册

八、第三组数据表设计——章节及知识点体系
这一部分是本轮数据库设计的重点。
建议正式采用教材章节树与独立知识点树双体系。
两套体系通过多对多关联共同服务于题目分类及检索。

8.1 教材章节与知识点的区别
比较项目教材章节知识点主要用途按教材教学顺序分类按知识内容分类所属对象某一册教材某一学科是否与教材版本有关是可以跨版本是否支持多级目录支持支持是否允许跨教材共享每册教材独立支持是否用于题目检索支持支持是否用于组卷筛选支持支持
例如，同一个二次函数知识点可能出现在不同版本教材的不同章节中。
<TEXT>教材版本A
└── 第22章 二次函数
    └── 22.1 二次函数的图象和性质

教材版本B
└── 第2章 二次函数
    └── 第2节 二次函数的图象与性质

教材版本C
└── 第5章 二次函数
    └── 第3节 二次函数的性质
以上为教学目录结构示例。
这三个章节可以共同关联到同一个知识点。
<TEXT>数学
└── 函数
    └── 二次函数
        └── 二次函数的图象与性质
用户按知识点检索时，可以同时检索不同教材版本中的相关题目。

B08　chapters 章节目录表
8.2.1 数据表用途
保存某一册教材下完整的章节目录树。
采用邻接表模型，通过 parent_id 表示父子关系。
8.2.2 完整字段设计
字段类型非空默认值说明idTEXT是—章节UUIDsubject_idTEXT是—所属学科textbook_idTEXT是—所属教材parent_idTEXT否NULL上级章节codeTEXT是—教材内唯一编码nameTEXT是—章节名称sort_orderINTEGER是0同级排列顺序is_enabledINTEGER是1是否启用created_atINTEGER是—创建时间updated_atINTEGER是—修改时间
8.2.3 目录结构示例
<TEXT>九年级数学上册
│
├── 第21章 一元二次方程
│   ├── 21.1 一元二次方程
│   ├── 21.2 解一元二次方程
│   │   ├── 21.2.1 配方法
│   │   ├── 21.2.2 公式法
│   │   └── 21.2.3 因式分解法
│   └── 21.3 实际问题与一元二次方程
│
├── 第22章 二次函数
│   ├── 22.1 二次函数的图象和性质
│   ├── 22.2 二次函数与一元二次方程
│   └── 22.3 实际问题与二次函数
│
└── 第23章 旋转
    ├── 23.1 图形的旋转
    ├── 23.2 中心对称
    └── 23.3 课题学习
数据库结构支持多级章节。
Q08确认的一级独立子题限制仅应用于题目内部结构，教材章节目录可以拥有更多层级。
8.2.4 数据存储示例
为便于阅读，下表使用简化ID表示实际UUID。
idtextbook_idparent_idcodenameC001BOOK01NULLCH21第21章 一元二次方程C002BOOK01C001CH21_121.1 一元二次方程C003BOOK01C001CH21_221.2 解一元二次方程C004BOOK01C003CH21_2_1配方法C005BOOK01C003CH21_2_2公式法C006BOOK01C003CH21_2_3因式分解法
8.2.5 跨教材关联保护
使用复合外键约束。
<SQL>FOREIGN KEY (textbook_id, parent_id)
REFERENCES chapters(textbook_id, id)
这样可以保证子章节与父章节属于同一册教材。
8.2.6 防止循环目录
数据库需要阻止以下错误关系。
<TEXT>章节A
└── 章节B
    └── 章节C
        └── 章节A
本轮建表SQL将使用递归CTE及数据库触发器，在新增章节和移动章节时检查祖先关系。
检查到循环后终止相关写入操作。
8.2.7 章节操作规则
操作允许情况新增根章节允许新增子章节允许修改章节名称允许修改章节排列顺序允许同一教材内移动章节检查通过后允许设置自身为父章节禁止设置后代章节为父章节禁止将其他教材章节设置为父章节禁止删除仍有子章节的章节禁止直接删除删除仍被正式题目引用的章节禁止直接删除停用已有章节允许

B09　knowledge_points 知识点表
8.3.1 数据表用途
构建独立于教材章节的学科知识点体系。
本轮建议知识点以学科作为管理范围，允许同一学科不同年级和教材版本共享知识点。
8.3.2 完整字段设计
字段类型非空说明idTEXT是知识点UUIDsubject_idTEXT是所属学科parent_idTEXT否上级知识点codeTEXT是学科内唯一编码nameTEXT是知识点名称descriptionTEXT否知识点说明sort_orderINTEGER是排列顺序is_enabledINTEGER是是否启用created_atINTEGER是创建时间updated_atINTEGER是修改时间
8.3.3 初中数学知识点体系示例
<TEXT>数学知识点
│
├── 数与代数
│   ├── 有理数
│   │   ├── 正数和负数
│   │   ├── 数轴
│   │   ├── 相反数
│   │   ├── 绝对值
│   │   └── 有理数运算
│   │
│   ├── 整式与分式
│   │   ├── 整式运算
│   │   ├── 乘法公式
│   │   ├── 因式分解
│   │   └── 分式运算
│   │
│   ├── 方程与不等式
│   │   ├── 一元一次方程
│   │   ├── 二元一次方程组
│   │   ├── 一元二次方程
│   │   └── 一元一次不等式
│   │
│   └── 函数
│       ├── 一次函数
│       ├── 反比例函数
│       └── 二次函数
│           ├── 二次函数的概念
│           ├── 二次函数解析式
│           ├── 二次函数的图象
│           ├── 二次函数的性质
│           ├── 二次函数的最值
│           └── 二次函数综合应用
│
├── 图形与几何
│   ├── 相交线与平行线
│   ├── 三角形
│   ├── 全等三角形
│   ├── 等腰三角形
│   ├── 勾股定理
│   ├── 平行四边形
│   ├── 相似三角形
│   ├── 圆
│   └── 锐角三角函数
│
├── 统计与概率
│   ├── 数据收集
│   ├── 数据分析
│   ├── 平均数
│   ├── 方差
│   └── 概率
│
└── 综合与实践
    ├── 数学建模
    ├── 阅读理解
    └── 实际问题
以上仅为初始分类结构示例，正式初始化知识点库可以作为后续独立的数据准备工作。
8.3.4 数据完整性规则

同一学科内知识点编码唯一。
同一学科允许不同分支出现相同显示名称。
父知识点与子知识点必须属于同一学科。
不允许将自身或后代设置为父知识点。
删除前检查子节点及其他正式引用。
支持停用、重命名及同一学科内部调整位置。


B10　chapter_knowledge_points 章节知识点关联表
8.4.1 数据表用途
保存教材章节与独立知识点之间的多对多映射。
8.4.2 字段设计
字段类型非空说明chapter_idTEXT是章节IDknowledge_point_idTEXT是知识点IDsubject_idTEXT是共同所属学科created_atINTEGER是关联创建时间
8.4.3 主键设计
<SQL>PRIMARY KEY (
    chapter_id,
    knowledge_point_id
)
8.4.4 关联示例
教材章节关联知识点人教版A二次函数的图象和性质二次函数的图象人教版A二次函数的图象和性质二次函数的性质人教版A二次函数的图象和性质二次函数的最值北师大版A二次函数的图象二次函数的图象北师大版A二次函数的性质二次函数的性质
#mermaid-1797384973502{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;fill:#333;}#mermaid-1797384973502 .error-icon{fill:#552222;}#mermaid-1797384973502 .error-text{fill:#552222;stroke:#552222;}#mermaid-1797384973502 .edge-thickness-normal{stroke-width:1px;}#mermaid-1797384973502 .edge-thickness-thick{stroke-width:3.5px;}#mermaid-1797384973502 .edge-pattern-solid{stroke-dasharray:0;}#mermaid-1797384973502 .edge-thickness-invisible{stroke-width:0;fill:none;}#mermaid-1797384973502 .edge-pattern-dashed{stroke-dasharray:3;}#mermaid-1797384973502 .edge-pattern-dotted{stroke-dasharray:2;}#mermaid-1797384973502 .marker{fill:#333333;stroke:#333333;}#mermaid-1797384973502 .marker.cross{stroke:#333333;}#mermaid-1797384973502 svg{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;}#mermaid-1797384973502 p{margin:0;}#mermaid-1797384973502 .label{font-family:"trebuchet ms",verdana,arial,sans-serif;color:#333;}#mermaid-1797384973502 .cluster-label text{fill:#333;}#mermaid-1797384973502 .cluster-label span{color:#333;}#mermaid-1797384973502 .cluster-label span p{background-color:transparent;}#mermaid-1797384973502 .label text,#mermaid-1797384973502 span{fill:#333;color:#333;}#mermaid-1797384973502 .node rect,#mermaid-1797384973502 .node circle,#mermaid-1797384973502 .node ellipse,#mermaid-1797384973502 .node polygon,#mermaid-1797384973502 .node path{fill:#ECECFF;stroke:#9370DB;stroke-width:1px;}#mermaid-1797384973502 .rough-node .label text,#mermaid-1797384973502 .node .label text,#mermaid-1797384973502 .image-shape .label,#mermaid-1797384973502 .icon-shape .label{text-anchor:middle;}#mermaid-1797384973502 .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#mermaid-1797384973502 .rough-node .label,#mermaid-1797384973502 .node .label,#mermaid-1797384973502 .image-shape .label,#mermaid-1797384973502 .icon-shape .label{text-align:center;}#mermaid-1797384973502 .node.clickable{cursor:pointer;}#mermaid-1797384973502 .root .anchor path{fill:#333333!important;stroke-width:0;stroke:#333333;}#mermaid-1797384973502 .arrowheadPath{fill:#333333;}#mermaid-1797384973502 .edgePath .path{stroke:#333333;stroke-width:2.0px;}#mermaid-1797384973502 .flowchart-link{stroke:#333333;fill:none;}#mermaid-1797384973502 .edgeLabel{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384973502 .edgeLabel p{background-color:rgba(232,232,232, 0.8);}#mermaid-1797384973502 .edgeLabel rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384973502 .labelBkg{background-color:rgba(232, 232, 232, 0.5);}#mermaid-1797384973502 .cluster rect{fill:#ffffde;stroke:#aaaa33;stroke-width:1px;}#mermaid-1797384973502 .cluster text{fill:#333;}#mermaid-1797384973502 .cluster span{color:#333;}#mermaid-1797384973502 div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:12px;background:hsl(80, 100%, 96.2745098039%);border:1px solid #aaaa33;border-radius:2px;pointer-events:none;z-index:100;}#mermaid-1797384973502 .flowchartTitleText{text-anchor:middle;font-size:18px;fill:#333;}#mermaid-1797384973502 rect.text{fill:none;stroke-width:0;}#mermaid-1797384973502 .icon-shape,#mermaid-1797384973502 .image-shape{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384973502 .icon-shape p,#mermaid-1797384973502 .image-shape p{background-color:rgba(232,232,232, 0.8);padding:2px;}#mermaid-1797384973502 .icon-shape rect,#mermaid-1797384973502 .image-shape rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384973502 :root{--mermaid-font-family:"trebuchet ms",verdana,arial,sans-serif;}教材A章节1教材A章节2教材B章节1二次函数图象二次函数性质二次函数最值
8.4.5 跨学科保护
采用两组复合外键。
<SQL>FOREIGN KEY (subject_id, chapter_id)
REFERENCES chapters(subject_id, id)
<SQL>FOREIGN KEY (subject_id, knowledge_point_id)
REFERENCES knowledge_points(subject_id, id)
数学教材章节只能直接映射数学知识点。
8.4.6 与题目知识点的区别
章节知识点映射主要用于辅助录入和筛选。
例如，某一章节关联了10个知识点，而当前题目实际只涉及其中3个知识点。
题目保存时应独立保存所选择的3个知识点。
后续新增或删除章节知识点映射，不影响已经正式保存的题目知识点关联。

九、第四组数据表设计——作答类型、业务题型、内容特征及难度
根据Q10已经确认的方案，这几类数据分别管理。
这是整个系统后续支持多学科题库的重要设计。
9.1 题目分类结构
假设存在一道数学题。

已知二次函数 $y=x^2-4x+3$。
（1）求该函数图象的顶点坐标。
（2）求该函数图象与 $x$ 轴的交点坐标。
（3）画出该函数的大致图象。

在数据库中，可以形成以下分类信息。
属性内容学科数学年级九年级主章节二次函数作答类型主观作答业务题型函数综合题内容特征计算、作图、综合知识点二次函数顶点、函数零点、函数图象难度等级中等标签期末复习、典型题来源教师自编
每一个子题还可以拥有独立的作答类型、分值及答案。
具体题目存储结构将在EQB-005-C设计。

B11　answer_types 作答类型表
9.2.1 数据表用途
定义题目要求学生如何作答，以及后续答案结构、选项编辑器和默认答题区域所采用的处理方式。
9.2.2 字段设计
采用公共字段组合P1。
9.2.3 建议初始化数据
codename默认作答形式SINGLE_CHOICE单项选择选择一个选项MULTIPLE_CHOICE多项选择选择多个选项TRUE_FALSE判断正确或错误FILL_BLANK填空一个或多个空WRITTEN主观作答文字、公式及图形作答COMPOSITE组合题包含独立子题
作图、证明、计算等教学属性还可以通过业务题型和内容特征进行表达。
9.2.4 特殊约束
部分内置作答类型将与编辑器及答案结构直接关联。
例如：
<TEXT>SINGLE_CHOICE
    ├── 显示选项编辑器
    ├── 检查单选答案
    └── 答题卡生成单选区域

FILL_BLANK
    ├── 显示填空位置
    ├── 管理各空答案
    └── 生成填空答题区域

COMPOSITE
    ├── 显示主题干
    ├── 管理一级独立子题
    └── 按子题生成答案及答题区域
内置作答类型的业务编码建议由应用层保护，避免修改后导致已有编辑功能失效。
新增需要特殊编辑行为的作答类型时，还需要对应的应用处理逻辑。

B12　question_types 业务题型表
9.3.1 数据表用途
描述教师在教学、教研及组卷中使用的题型分类。
不同学科可以独立维护自己的业务题型。
9.3.2 字段设计
采用公共字段组合P1，并增加以下字段。
字段类型非空外键subject_idTEXT是subjects.iddescriptionTEXT否—
9.3.3 数学业务题型示例
codenameBASIC_CALCULATION基础计算题SIMPLIFICATION化简求值题EQUATION方程求解题APPLICATION实际应用题GEOMETRY_PROOF几何证明题GEOMETRY_GENERAL几何综合题FUNCTION_GENERAL函数综合题DRAWING作图题STATISTICS统计分析题PROBABILITY概率题READING数学阅读理解题EXPLORATION探究题
9.3.4 唯一约束
<SQL>UNIQUE (subject_id, code)
其他学科可以拥有各自的业务题型体系。

B13　content_features 内容特征表
9.4.1 数据表用途
描述一道题所包含的考查方式或内容特点。
同一道题允许关联多个内容特征。
9.4.2 字段设计
采用公共字段组合P1，第一版按全局特征库设计。
9.4.3 建议初始化数据
codenameCALCULATION计算PROOF证明DRAWING作图REASONING推理ANALYSIS分析APPLICATION实际应用READING阅读理解EXPLORATION探究MODELING数学建模COMPREHENSIVE综合OPEN_ENDED开放性MULTI_SOLUTION一题多解
例如一道几何综合题可以同时具有以下特征。
<TEXT>几何综合题
│
├── 计算
├── 证明
├── 作图
├── 推理
└── 综合
题目与内容特征之间建立多对多关系。

B14　difficulty_levels 难度等级表
9.5.1 数据表用途
统一管理题目难度等级，为检索筛选、题量统计及后续组卷提供依据。
9.5.2 字段设计
字段类型非空说明idTEXT是难度UUIDcodeTEXT是难度编码nameTEXT是显示名称level_noINTEGER是难度排序等级is_enabledINTEGER是是否启用created_atINTEGER是创建时间updated_atINTEGER是修改时间
9.5.3 建议初始化等级
level_nocode名称界面显示示例10VERY_EASY容易★☆☆☆☆20EASY较易★★☆☆☆30MEDIUM中等★★★☆☆40HARD较难★★★★☆50VERY_HARD困难★★★★★
采用10、20、30等排序值，方便后续在两个难度之间插入自定义等级。
难度等级采用教师评价维度保存。未来如果增加基于学生答题统计的实际得分率，可以单独保存统计指标，避免影响教师原有难度评价。

十、第五组数据表设计——标签管理
10.1 标签的使用场景
标签主要用于教师个人灵活管理题目。
例如：
<TEXT>重点题
易错题
经典题
压轴题
中考真题
期末复习
课堂例题
课后作业
培优训练
基础巩固
一题多解
需要校对
同一道题可以拥有多个标签。

B15　tag_categories 标签分类表
10.2.1 数据表用途
当自定义标签数量较多时，通过分类提高管理效率。
采用公共字段组合P1。
10.2.2 初始化数据示例
codenameTEACHING教学用途EXAM考试用途IMPORTANCE重要程度STUDENT学生训练REVIEW复习专题MANAGEMENT题库管理

B16　tags 标签表
10.3.1 字段设计
采用公共字段组合P2，并增加以下字段。
字段类型非空说明category_idTEXT否标签分类IDcolorTEXT否标签显示颜色
10.3.2 标签示例
分类标签名称显示颜色示例教学用途课堂例题#2563EB教学用途课后作业#0891B2考试用途中考真题#DC2626重要程度重点题#EA580C学生训练易错题#D97706学生训练培优题#7C3AED题库管理需要校对#64748B
10.3.3 唯一性规则

同一标签分类内不允许重复名称。
不同分类可以存在同名标签。
未分类标签之间不允许重复名称。
标签允许不设置分类。
颜色允许为空。

由于SQLite普通唯一约束允许存在多个NULL，因此未分类标签需要单独建立部分唯一索引。
<SQL>CREATE UNIQUE INDEX uq_tags_ungrouped_name
ON tags(name)
WHERE category_id IS NULL;
这可以防止多次创建同名的未分类标签。

十一、第六组数据表设计——题目来源管理
题目来源需要支持教材、练习册、试卷、教师自编等多种实际情况。
B17　source_types 来源类型表
11.1.1 字段设计
采用公共字段组合P1。
11.1.2 建议初始化数据
codenameTEXTBOOK教材WORKBOOK练习册EXAM_PAPER考试试卷ENTRANCE_EXAM中考真题SIMULATION模拟试卷SCHOOL_EXAM校内考试SELF_CREATED教师自编ONLINE网络资料OTHER其他来源

B18　sources 题目来源表
11.2.1 数据表用途
保存实际资料来源。
例如，同一份中考试卷可能包含25道题目，在正式题库中可以共享一条来源记录。
11.2.2 完整字段设计
字段类型非空说明idTEXT是来源UUIDsource_type_idTEXT是来源类型textbook_idTEXT否关联教材nameTEXT是来源名称source_yearINTEGER否来源年份regionTEXT否地区organizationTEXT否学校、出版社或机构notesTEXT否来源备注is_enabledINTEGER是是否启用created_atINTEGER是创建时间updated_atINTEGER是修改时间
11.2.3 来源数据示例
来源名称类型年份地区2025年某市中考数学试卷中考真题2025某市九年级数学期末考试校内考试2025本校九年级数学上册教材——九年级数学同步训练练习册——教师自编二次函数专题教师自编2026—
11.2.4 来源与题目的关联设计
资料来源记录保存来源本身的信息。
每道题在资料中的具体位置，将由后续题目来源关联表负责保存。
<TEXT>来源
2025年某市中考数学试卷
│
├── 题目A
│   ├── 原始题号  第1题
│   └── 原始页码  第1页
│
├── 题目B
│   ├── 原始题号  第12题
│   └── 原始页码  第3页
│
└── 题目C
    ├── 原始题号  第25题
    └── 原始页码  第8页
后续题目来源关联表建议支持以下信息。
字段用途question_version_id题目版本IDsource_id来源IDoriginal_question_no原始题号page_reference原始页码或页码范围is_primary是否主要来源notes题目来源补充说明
这样同一道题在不同资料中出现时，也可以记录多个来源。

十二、完整SQLite建表SQL
12.1 建议文件名称
<TEXT>005b_education_foundation.sql
本脚本面向全新的测试数据库，正式工程阶段将纳入统一数据库迁移机制。
使用SQLite STRICT 表模式，增强字段类型约束。
<SQL>PRAGMA foreign_keys = ON;

BEGIN IMMEDIATE;

-- ============================================================
-- B01 学段表
-- ============================================================

CREATE TABLE education_stages (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B02 学科表
-- ============================================================

CREATE TABLE subjects (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B03 学段学科关联表
-- ============================================================

CREATE TABLE stage_subjects (
    stage_id TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    PRIMARY KEY(stage_id, subject_id),

    FOREIGN KEY(stage_id)
        REFERENCES education_stages(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;

CREATE INDEX idx_stage_subjects_subject
ON stage_subjects(subject_id, stage_id);

-- ============================================================
-- B04 年级表
-- ============================================================

CREATE TABLE grades (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    stage_id TEXT NOT NULL,
    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    UNIQUE(stage_id, code),
    UNIQUE(stage_id, id),

    FOREIGN KEY(stage_id)
        REFERENCES education_stages(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_grades_stage_sort
ON grades(stage_id, sort_order, id);

-- ============================================================
-- B05 教材版本表
-- ============================================================

CREATE TABLE textbook_editions (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    publisher TEXT,
    revision_label TEXT,
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B06 教材册别表
-- ============================================================

CREATE TABLE textbook_volumes (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B07 教材表
-- ============================================================

CREATE TABLE textbooks (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    stage_id TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    grade_id TEXT NOT NULL,
    edition_id TEXT NOT NULL,
    volume_id TEXT NOT NULL,

    isbn TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    UNIQUE(grade_id, subject_id, edition_id, volume_id),
    UNIQUE(subject_id, id),

    FOREIGN KEY(stage_id, subject_id)
        REFERENCES stage_subjects(stage_id, subject_id)
        ON DELETE RESTRICT,

    FOREIGN KEY(stage_id, grade_id)
        REFERENCES grades(stage_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(edition_id)
        REFERENCES textbook_editions(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(volume_id)
        REFERENCES textbook_volumes(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_textbooks_stage_subject_grade
ON textbooks(
    stage_id,
    subject_id,
    grade_id,
    sort_order,
    id
);

CREATE INDEX idx_textbooks_edition
ON textbooks(edition_id);

CREATE INDEX idx_textbooks_volume
ON textbooks(volume_id);

-- ============================================================
-- B08 章节目录表
-- ============================================================

CREATE TABLE chapters (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    subject_id TEXT NOT NULL,
    textbook_id TEXT NOT NULL,
    parent_id TEXT,

    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    CHECK(parent_id IS NULL OR parent_id <> id),

    UNIQUE(textbook_id, code),
    UNIQUE(textbook_id, id),
    UNIQUE(subject_id, id),

    FOREIGN KEY(subject_id, textbook_id)
        REFERENCES textbooks(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(textbook_id, parent_id)
        REFERENCES chapters(textbook_id, id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_chapters_textbook_parent_sort
ON chapters(textbook_id, parent_id, sort_order, id);

-- ============================================================
-- 章节新增防环触发器
-- ============================================================

CREATE TRIGGER trg_chapters_insert_cycle
AFTER INSERT ON chapters
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'chapter_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT c.parent_id
            FROM chapters AS c
            JOIN ancestors AS a ON c.id = a.id
            WHERE c.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- 章节移动防环触发器
-- ============================================================

CREATE TRIGGER trg_chapters_update_cycle
AFTER UPDATE OF id, parent_id, textbook_id ON chapters
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'chapter_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT c.parent_id
            FROM chapters AS c
            JOIN ancestors AS a ON c.id = a.id
            WHERE c.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- B09 知识点表
-- ============================================================

CREATE TABLE knowledge_points (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    subject_id TEXT NOT NULL,
    parent_id TEXT,

    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    description TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    CHECK(parent_id IS NULL OR parent_id <> id),

    UNIQUE(subject_id, code),
    UNIQUE(subject_id, id),

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, parent_id)
        REFERENCES knowledge_points(subject_id, id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_knowledge_points_subject_parent_sort
ON knowledge_points(subject_id, parent_id, sort_order, id);

-- ============================================================
-- 知识点新增防环触发器
-- ============================================================

CREATE TRIGGER trg_knowledge_points_insert_cycle
AFTER INSERT ON knowledge_points
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'knowledge_point_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT k.parent_id
            FROM knowledge_points AS k
            JOIN ancestors AS a ON k.id = a.id
            WHERE k.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- 知识点移动防环触发器
-- ============================================================

CREATE TRIGGER trg_knowledge_points_update_cycle
AFTER UPDATE OF id, parent_id, subject_id ON knowledge_points
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'knowledge_point_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT k.parent_id
            FROM knowledge_points AS k
            JOIN ancestors AS a ON k.id = a.id
            WHERE k.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- B10 章节知识点关联表
-- ============================================================

CREATE TABLE chapter_knowledge_points (
    chapter_id TEXT NOT NULL,
    knowledge_point_id TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    created_at INTEGER NOT NULL,

    PRIMARY KEY(chapter_id, knowledge_point_id),

    FOREIGN KEY(subject_id, chapter_id)
        REFERENCES chapters(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, knowledge_point_id)
        REFERENCES knowledge_points(subject_id, id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;

CREATE INDEX idx_chapter_knowledge_points_reverse
ON chapter_knowledge_points(knowledge_point_id, chapter_id);

-- ============================================================
-- B11 作答类型表
-- ============================================================

CREATE TABLE answer_types (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B12 业务题型表
-- ============================================================

CREATE TABLE question_types (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    subject_id TEXT NOT NULL,

    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    description TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    UNIQUE(subject_id, code),
    UNIQUE(subject_id, id),

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_question_types_subject_sort
ON question_types(subject_id, sort_order, id);

-- ============================================================
-- B13 内容特征表
-- ============================================================

CREATE TABLE content_features (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B14 难度等级表
-- ============================================================

CREATE TABLE difficulty_levels (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    level_no INTEGER NOT NULL UNIQUE
        CHECK(level_no > 0),

    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B15 标签分类表
-- ============================================================

CREATE TABLE tag_categories (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B16 标签表
-- ============================================================

CREATE TABLE tags (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    category_id TEXT,
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    color TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    CHECK(
        color IS NULL OR (
            length(color) = 7
            AND substr(color, 1, 1) = '#'
            AND substr(color, 2)
                NOT GLOB '*[^0-9A-Fa-f]*'
        )
    ),

    FOREIGN KEY(category_id)
        REFERENCES tag_categories(id)
        ON DELETE RESTRICT
) STRICT;

CREATE UNIQUE INDEX uq_tags_grouped_name
ON tags(category_id, name)
WHERE category_id IS NOT NULL;

CREATE UNIQUE INDEX uq_tags_ungrouped_name
ON tags(name)
WHERE category_id IS NULL;

CREATE INDEX idx_tags_category_sort
ON tags(category_id, sort_order, id);

-- ============================================================
-- B17 来源类型表
-- ============================================================

CREATE TABLE source_types (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B18 题目来源表
-- ============================================================

CREATE TABLE sources (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    source_type_id TEXT NOT NULL,
    textbook_id TEXT,

    name TEXT NOT NULL CHECK(trim(name) <> ''),
    source_year INTEGER
        CHECK(source_year BETWEEN 1 AND 9999),

    region TEXT,
    organization TEXT,
    notes TEXT,

    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    FOREIGN KEY(source_type_id)
        REFERENCES source_types(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(textbook_id)
        REFERENCES textbooks(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_sources_type_year
ON sources(source_type_id, source_year DESC, id);

CREATE INDEX idx_sources_textbook
ON sources(textbook_id);

COMMIT;
12.2 SQL脚本使用说明
项目要求数据库版本SQLite 3.37.0或以上建表环境新建空数据库外键检查每个数据库连接均需启用数据类型模式STRICT主键生成应用层生成UUID时间字段应用层提供UTC毫秒时间戳事务失败调用方执行回滚并记录错误正式升级纳入后续独立迁移脚本
需要特别注意，SQLite的外键启用设置作用于当前连接。
正式应用后续建立每个数据库连接时，都要执行并检查以下配置。
<SQL>PRAGMA foreign_keys = ON;

PRAGMA foreign_keys;
预期返回值为 1。

十三、数据库索引设计汇总
除了主键及唯一约束自动形成的索引，本轮SQL显式建立以下14个索引。
编号索引名称主要用途I01idx_stage_subjects_subject根据学科查询适用学段I02idx_grades_stage_sort查询学段下的年级I03idx_textbooks_stage_subject_grade按学段、学科及年级查询教材I04idx_textbooks_edition根据教材版本查询教材I05idx_textbooks_volume根据册别查询教材I06idx_chapters_textbook_parent_sort加载指定父章节下的目录I07idx_knowledge_points_subject_parent_sort加载知识点子目录I08idx_chapter_knowledge_points_reverse根据知识点反查教材章节I09idx_question_types_subject_sort查询学科业务题型I10uq_tags_grouped_name同一分类内标签名称唯一I11uq_tags_ungrouped_name未分类标签名称唯一I12idx_tags_category_sort加载分类下的标签I13idx_sources_type_year根据来源类型及年份查询I14idx_sources_textbook根据教材查询资料来源
13.1 数据库触发器汇总
编号触发器用途TR01trg_chapters_insert_cycle防止新增章节形成循环TR02trg_chapters_update_cycle防止移动章节形成循环TR03trg_knowledge_points_insert_cycle防止新增知识点形成循环TR04trg_knowledge_points_update_cycle防止移动知识点形成循环
本轮对数据库查询性能所做的是结构和索引设计，实际执行效率仍需在EQB-005-H阶段通过查询计划及规模测试验证。

十四、常用业务查询SQL设计
以下查询可以作为后续Repository数据访问层的实现参考。
14.1 查询某学段下的全部启用学科
<SQL>SELECT
    s.id,
    s.code,
    s.name,
    s.sort_order
FROM subjects AS s
JOIN stage_subjects AS ss
    ON ss.subject_id = s.id
JOIN education_stages AS es
    ON es.id = ss.stage_id
WHERE ss.stage_id = :stage_id
  AND es.is_enabled = 1
  AND ss.is_enabled = 1
  AND s.is_enabled = 1
ORDER BY s.sort_order, s.id;
预期界面效果：
<TEXT>当前学段  初中

可选学科
├── 数学
├── 语文
├── 英语
├── 物理
└── 化学
14.2 查询指定学段及学科的可用教材
<SQL>SELECT
    t.id,
    t.name,
    g.name AS grade_name,
    e.name AS edition_name,
    e.revision_label,
    v.name AS volume_name
FROM textbooks AS t
JOIN grades AS g
    ON g.id = t.grade_id
JOIN textbook_editions AS e
    ON e.id = t.edition_id
JOIN textbook_volumes AS v
    ON v.id = t.volume_id
JOIN education_stages AS es
    ON es.id = t.stage_id
JOIN subjects AS s
    ON s.id = t.subject_id
JOIN stage_subjects AS ss
    ON ss.stage_id = t.stage_id
   AND ss.subject_id = t.subject_id
WHERE t.stage_id = :stage_id
  AND t.subject_id = :subject_id
  AND t.is_enabled = 1
  AND g.is_enabled = 1
  AND e.is_enabled = 1
  AND v.is_enabled = 1
  AND es.is_enabled = 1
  AND s.is_enabled = 1
  AND ss.is_enabled = 1
ORDER BY
    g.sort_order,
    e.sort_order,
    v.sort_order,
    t.sort_order,
    t.id;
14.3 查询某册教材的一级章节
<SQL>SELECT
    id,
    code,
    name,
    sort_order
FROM chapters
WHERE textbook_id = :textbook_id
  AND parent_id IS NULL
  AND is_enabled = 1
ORDER BY sort_order, id;
14.4 查询指定章节的直接子章节
<SQL>SELECT
    id,
    code,
    name,
    sort_order
FROM chapters
WHERE textbook_id = :textbook_id
  AND parent_id = :parent_id
  AND is_enabled = 1
ORDER BY sort_order, id;
目录界面可以采用按需加载方式，用户展开某个节点时再读取其直接子章节。
14.5 查询一个章节及其全部下级章节
<SQL>WITH RECURSIVE chapter_tree AS (
    SELECT
        id,
        parent_id,
        name,
        0 AS depth
    FROM chapters
    WHERE id = :chapter_id

    UNION ALL

    SELECT
        c.id,
        c.parent_id,
        c.name,
        ct.depth + 1
    FROM chapters AS c
    JOIN chapter_tree AS ct
        ON c.parent_id = ct.id
    WHERE c.textbook_id = :textbook_id
)
SELECT
    id,
    parent_id,
    name,
    depth
FROM chapter_tree;
该查询适用于未来以下功能。
<TEXT>用户选择

第21章 一元二次方程

☑ 包含全部子章节

检索范围
├── 21.1 一元二次方程
├── 21.2 解一元二次方程
│   ├── 配方法
│   ├── 公式法
│   └── 因式分解法
└── 21.3 实际问题
正式调用时应保证传入的 textbook_id 与根节点所属教材一致。
14.6 查询知识点完整路径
例如用户选择了“二次函数的最值”。
<SQL>WITH RECURSIVE knowledge_path AS (
    SELECT
        id,
        parent_id,
        name,
        0 AS depth
    FROM knowledge_points
    WHERE id = :knowledge_point_id

    UNION ALL

    SELECT
        k.id,
        k.parent_id,
        k.name,
        p.depth + 1
    FROM knowledge_points AS k
    JOIN knowledge_path AS p
        ON k.id = p.parent_id
)
SELECT
    id,
    name,
    depth
FROM knowledge_path
ORDER BY depth DESC;
界面可以按照查询结果生成路径。
<TEXT>数与代数 > 函数 > 二次函数 > 二次函数的最值
数据库中只需要保存父子关系，避免重复保存完整路径字符串。
14.7 查询某章节直接关联的知识点
<SQL>SELECT
    kp.id,
    kp.code,
    kp.name,
    kp.description
FROM chapter_knowledge_points AS ckp
JOIN knowledge_points AS kp
    ON kp.id = ckp.knowledge_point_id
WHERE ckp.chapter_id = :chapter_id
  AND kp.is_enabled = 1
ORDER BY kp.sort_order, kp.id;
14.8 根据知识点反查不同教材的相关章节
<SQL>SELECT
    e.name AS edition_name,
    e.revision_label,
    g.name AS grade_name,
    v.name AS volume_name,
    t.name AS textbook_name,
    c.id AS chapter_id,
    c.name AS chapter_name
FROM chapter_knowledge_points AS ckp
JOIN chapters AS c
    ON c.id = ckp.chapter_id
JOIN textbooks AS t
    ON t.id = c.textbook_id
JOIN textbook_editions AS e
    ON e.id = t.edition_id
JOIN grades AS g
    ON g.id = t.grade_id
JOIN textbook_volumes AS v
    ON v.id = t.volume_id
WHERE ckp.knowledge_point_id = :knowledge_point_id
ORDER BY
    e.sort_order,
    g.sort_order,
    v.sort_order,
    c.sort_order,
    c.id;
这个查询是未来跨教材版本组卷及教学资源迁移的重要基础。

十五、基础数据删除及历史数据保护规则
本节与Q12、Q13、Q14、Q28及Q29直接关联。
15.1 基础数据删除规则
数据对象已被引用时无引用时学段允许停用检查后删除学科允许停用检查后删除年级允许停用检查后删除教材版本允许停用检查后删除教材册别允许停用检查后删除教材允许停用检查后删除章节检查子章节及题目引用检查后删除知识点检查下级节点及题目引用检查后删除作答类型内置类型受应用保护自定义类型检查后处理业务题型允许停用检查后删除内容特征允许停用检查后删除难度等级允许停用检查后删除标签分类先处理下属标签检查后删除标签检查题目引用检查后删除来源类型允许停用检查后删除来源检查题目来源引用检查后删除
本轮18张表之间的直接引用已经采用 ON DELETE RESTRICT 保护。
未来正式题目及历史版本的引用保护需要在对应数据表建立时继续补充。
15.2 基础数据重命名与历史版本
假设原知识点名称为：
<TEXT>二次函数的最大值和最小值
用户后来将其修改为：
<TEXT>二次函数的最值
建议采用以下处理机制。
数据位置显示内容当前知识点管理二次函数的最值当前题库分类及筛选二次函数的最值原题历史版本当时保存的知识点名称原有试卷独立快照当时保存的分类信息新建试卷当前分类信息
因此，后续正式版本设计中建议同时保存分类关联ID与必要的历史显示信息。
例如：
<JSON>{
  "knowledgePointId": "550e8400-e29b-41d4-a716-446655440000",
  "nameAtSave": "二次函数的最大值和最小值",
  "pathAtSave": [
    "数与代数",
    "函数",
    "二次函数",
    "二次函数的最大值和最小值"
  ]
}
这种方式可以兼顾当前分类管理与历史数据还原。
15.3 基础数据调整时的保护范围
#mermaid-1797384973689{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;fill:#333;}#mermaid-1797384973689 .error-icon{fill:#552222;}#mermaid-1797384973689 .error-text{fill:#552222;stroke:#552222;}#mermaid-1797384973689 .edge-thickness-normal{stroke-width:1px;}#mermaid-1797384973689 .edge-thickness-thick{stroke-width:3.5px;}#mermaid-1797384973689 .edge-pattern-solid{stroke-dasharray:0;}#mermaid-1797384973689 .edge-thickness-invisible{stroke-width:0;fill:none;}#mermaid-1797384973689 .edge-pattern-dashed{stroke-dasharray:3;}#mermaid-1797384973689 .edge-pattern-dotted{stroke-dasharray:2;}#mermaid-1797384973689 .marker{fill:#333333;stroke:#333333;}#mermaid-1797384973689 .marker.cross{stroke:#333333;}#mermaid-1797384973689 svg{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;}#mermaid-1797384973689 p{margin:0;}#mermaid-1797384973689 .label{font-family:"trebuchet ms",verdana,arial,sans-serif;color:#333;}#mermaid-1797384973689 .cluster-label text{fill:#333;}#mermaid-1797384973689 .cluster-label span{color:#333;}#mermaid-1797384973689 .cluster-label span p{background-color:transparent;}#mermaid-1797384973689 .label text,#mermaid-1797384973689 span{fill:#333;color:#333;}#mermaid-1797384973689 .node rect,#mermaid-1797384973689 .node circle,#mermaid-1797384973689 .node ellipse,#mermaid-1797384973689 .node polygon,#mermaid-1797384973689 .node path{fill:#ECECFF;stroke:#9370DB;stroke-width:1px;}#mermaid-1797384973689 .rough-node .label text,#mermaid-1797384973689 .node .label text,#mermaid-1797384973689 .image-shape .label,#mermaid-1797384973689 .icon-shape .label{text-anchor:middle;}#mermaid-1797384973689 .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#mermaid-1797384973689 .rough-node .label,#mermaid-1797384973689 .node .label,#mermaid-1797384973689 .image-shape .label,#mermaid-1797384973689 .icon-shape .label{text-align:center;}#mermaid-1797384973689 .node.clickable{cursor:pointer;}#mermaid-1797384973689 .root .anchor path{fill:#333333!important;stroke-width:0;stroke:#333333;}#mermaid-1797384973689 .arrowheadPath{fill:#333333;}#mermaid-1797384973689 .edgePath .path{stroke:#333333;stroke-width:2.0px;}#mermaid-1797384973689 .flowchart-link{stroke:#333333;fill:none;}#mermaid-1797384973689 .edgeLabel{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384973689 .edgeLabel p{background-color:rgba(232,232,232, 0.8);}#mermaid-1797384973689 .edgeLabel rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384973689 .labelBkg{background-color:rgba(232, 232, 232, 0.5);}#mermaid-1797384973689 .cluster rect{fill:#ffffde;stroke:#aaaa33;stroke-width:1px;}#mermaid-1797384973689 .cluster text{fill:#333;}#mermaid-1797384973689 .cluster span{color:#333;}#mermaid-1797384973689 div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:12px;background:hsl(80, 100%, 96.2745098039%);border:1px solid #aaaa33;border-radius:2px;pointer-events:none;z-index:100;}#mermaid-1797384973689 .flowchartTitleText{text-anchor:middle;font-size:18px;fill:#333;}#mermaid-1797384973689 rect.text{fill:none;stroke-width:0;}#mermaid-1797384973689 .icon-shape,#mermaid-1797384973689 .image-shape{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384973689 .icon-shape p,#mermaid-1797384973689 .image-shape p{background-color:rgba(232,232,232, 0.8);padding:2px;}#mermaid-1797384973689 .icon-shape rect,#mermaid-1797384973689 .image-shape rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384973689 :root{--mermaid-font-family:"trebuchet ms",verdana,arial,sans-serif;}重命名停用删除存在不存在用户修改基础数据操作类型更新当前名称停止新建时选择检查全部关联关系存在正式引用阻止直接删除确认后删除保留历史版本显示信息已有试卷快照保持独立

十六、基础教育数据管理界面草案
具体视觉界面将在EQB-007阶段统一设计。
本节先根据数据库结构验证功能是否具有完整的数据管理入口。
16.1 基础数据管理中心
<TEXT>┌────────────────────────────────────────────────────────────────────┐
│ EduQuestionBank > 基础数据管理                                     │
├───────────────────┬────────────────────────────────────────────────┤
│                   │                                                │
│  教育体系         │  学段管理                                      │
│                   │                                                │
│  ● 学段管理       │  [新增学段] [修改] [停用] [删除]              │
│  ○ 学科管理       │                                                │
│  ○ 年级管理       │  ┌──────────────────────────────────────────┐  │
│                   │  │ 名称       编码       排序      状态     │  │
│  教材体系         │  ├──────────────────────────────────────────┤  │
│                   │  │ 小学       PRIMARY     10       启用     │  │
│  ○ 教材版本       │  │ 初中       JUNIOR      20       启用     │  │
│  ○ 教材册别       │  │ 高中       SENIOR      30       启用     │  │
│  ○ 教材管理       │  └──────────────────────────────────────────┘  │
│  ○ 章节目录       │                                                │
│  ○ 知识点管理     │  当前选中学段                                  │
│                   │                                                │
│  题目分类         │  名称      初中                                │
│                   │  编码      JUNIOR                              │
│  ○ 作答类型       │                                                │
│  ○ 业务题型       │  关联学科                                      │
│  ○ 内容特征       │                                                │
│  ○ 难度等级       │  ☑ 数学    ☑ 语文    ☑ 英语                  │
│                   │  ☑ 物理    ☑ 化学    ☑ 生物                  │
│  其他分类         │                                                │
│                   │                                    [保存]      │
│  ○ 标签管理       │                                                │
│  ○ 来源管理       │                                                │
└───────────────────┴────────────────────────────────────────────────┘
16.2 教材章节与知识点映射管理
<TEXT>┌────────────────────────────────────────────────────────────────────┐
│ 基础数据管理 > 章节与知识点映射                                    │
├────────────────────────────────────────────────────────────────────┤
│ 学段 [初中▼]  学科 [数学▼]  版本 [人教版▼]  教材 [九年级上册▼]    │
├─────────────────────────────┬──────────────────────────────────────┤
│ 教材章节                    │ 数学知识点                           │
│                             │                                      │
│ ▼ 第21章 一元二次方程       │ ▼ 数与代数                           │
│   ├─ 21.1 一元二次方程      │   ├─ 有理数                          │
│   ├─ 21.2 解一元二次方程    │   ├─ 整式与分式                      │
│   └─ 21.3 实际问题          │   ├─ 方程与不等式                    │
│                             │   └─ 函数                            │
│ ▼ 第22章 二次函数           │       ├─ 一次函数                    │
│   ├─ ● 22.1 图象和性质      │       ├─ 反比例函数                  │
│   ├─ 22.2 与一元二次方程    │       └─ 二次函数                    │
│   └─ 22.3 实际问题          │           ☐ 二次函数的概念           │
│                             │           ☑ 二次函数的图象           │
│ ▶ 第23章 旋转               │           ☑ 二次函数的性质           │
│                             │           ☑ 二次函数的最值           │
│ ▶ 第24章 圆                 │           ☐ 二次函数综合应用         │
│                             │                                      │
├─────────────────────────────┴──────────────────────────────────────┤
│ 当前章节已关联3个知识点                                            │
│                                                                    │
│ [新增章节] [编辑章节] [调整顺序] [新增知识点]          [保存关联]  │
└────────────────────────────────────────────────────────────────────┘
此处的章节与知识点关联可以被后续题目录入页面用于推荐相关知识点，减少重复设置工作。

十七、数据库独立验收脚本
为了使本节数据库设计能够直接进入后续工程验证，附上一份使用Node.js内置SQLite模块的独立测试脚本。
该脚本只在内存中创建测试数据库，不读取正式题库数据。
建议文件名称：
<TEXT>005b_education_foundation.test.mjs
运行环境建议使用支持 node:sqlite 的Node.js 22.13或以上版本。
<JAVASCRIPT>import assert from "node:assert/strict"
import { randomUUID } from "node:crypto"
import { readFileSync } from "node:fs"
import { DatabaseSync } from "node:sqlite"

const db = new DatabaseSync(":memory:")

const schema = readFileSync(
  new URL("./005b_education_foundation.sql", import.meta.url),
  "utf8"
)

db.exec(schema)

const now = Date.now()

function run(sql, ...params) {
  return db.prepare(sql).run(...params)
}

function get(sql, ...params) {
  return db.prepare(sql).get(...params)
}

function add(table, code, name, fields = {}) {
  const row = {
    id: randomUUID(),
    name,
    created_at: now,
    updated_at: now,
    ...fields
  }

  if (code !== null) {
    row.code = code
  }

  const keys = Object.keys(row)
  const placeholders = keys.map(() => "?").join(",")

  run(
    `INSERT INTO ${table}
     (${keys.join(",")})
     VALUES (${placeholders})`,
    ...Object.values(row)
  )

  return row.id
}

// 基础结构检查

assert.equal(
  get("PRAGMA foreign_keys").foreign_keys,
  1
)

assert.equal(
  get(`
    SELECT COUNT(*) AS total
    FROM sqlite_schema
    WHERE type = 'table'
      AND name NOT LIKE 'sqlite_%'
  `).total,
  18
)

assert.equal(
  get(`
    SELECT COUNT(*) AS total
    FROM sqlite_schema
    WHERE type = 'trigger'
  `).total,
  4
)

// 学段与学科

const junior = add(
  "education_stages",
  "JUNIOR",
  "初中"
)

const senior = add(
  "education_stages",
  "SENIOR",
  "高中"
)

const math = add(
  "subjects",
  "MATH",
  "数学"
)

const physics = add(
  "subjects",
  "PHYSICS",
  "物理"
)

function addStageSubject(stageId, subjectId) {
  run(
    `INSERT INTO stage_subjects
     (stage_id, subject_id, created_at, updated_at)
     VALUES (?, ?, ?, ?)`,
    stageId,
    subjectId,
    now,
    now
  )
}

addStageSubject(junior, math)
addStageSubject(junior, physics)
addStageSubject(senior, math)

// 重复学段学科关系应失败

assert.throws(
  () => addStageSubject(junior, math),
  /UNIQUE constraint failed/i
)

// 年级

const grade9 = add(
  "grades",
  "G09",
  "九年级",
  { stage_id: junior }
)

const grade10 = add(
  "grades",
  "G10",
  "高一年级",
  { stage_id: senior }
)

// 教材版本

const editionA = add(
  "textbook_editions",
  "EDITION_A",
  "教材版本A"
)

const editionB = add(
  "textbook_editions",
  "EDITION_B",
  "教材版本B"
)

const volume = add(
  "textbook_volumes",
  "VOLUME_1",
  "上册"
)

function addBook(code, editionId, overrides = {}) {
  return add(
    "textbooks",
    code,
    code,
    {
      stage_id: junior,
      subject_id: math,
      grade_id: grade9,
      edition_id: editionId,
      volume_id: volume,
      ...overrides
    }
  )
}

const bookA = addBook("BOOK_A", editionA)
const bookB = addBook("BOOK_B", editionB)

// 重复教材组合应失败

assert.throws(
  () => addBook("BOOK_DUPLICATE", editionA),
  /UNIQUE constraint failed/i
)

// 初中教材关联高中年级应失败

assert.throws(
  () => addBook("BOOK_INVALID", editionA, {
    grade_id: grade10
  }),
  /FOREIGN KEY constraint failed/i
)

// 章节

function addChapter(
  textbookId,
  code,
  name,
  parentId = null
) {
  return add(
    "chapters",
    code,
    name,
    {
      textbook_id: textbookId,
      subject_id: math,
      parent_id: parentId
    }
  )
}

const chapterA = addChapter(
  bookA,
  "CH22",
  "二次函数"
)

const chapterA1 = addChapter(
  bookA,
  "CH22_1",
  "二次函数图象",
  chapterA
)

const chapterA11 = addChapter(
  bookA,
  "CH22_1_1",
  "图象性质",
  chapterA1
)

const chapterB = addChapter(
  bookB,
  "CH02",
  "二次函数"
)

// 跨教材父子章节应失败

assert.throws(
  () => addChapter(
    bookB,
    "INVALID_PARENT",
    "错误章节",
    chapterA
  ),
  /FOREIGN KEY constraint failed/i
)

// 章节不能形成循环

assert.throws(
  () => run(
    `UPDATE chapters
     SET parent_id = ?
     WHERE id = ?`,
    chapterA11,
    chapterA
  ),
  /chapter_cycle/
)

// 多行新增形成循环时也应失败

const cycleA = randomUUID()
const cycleB = randomUUID()

assert.throws(
  () => run(
    `INSERT INTO chapters
     (
       id, textbook_id, subject_id, parent_id,
       code, name, created_at, updated_at
     )
     VALUES
       (?, ?, ?, ?, 'LOOP_A', '循环A', ?, ?),
       (?, ?, ?, ?, 'LOOP_B', '循环B', ?, ?)`,
    cycleA, bookA, math, cycleB, now, now,
    cycleB, bookA, math, cycleA, now, now
  ),
  /chapter_cycle/
)

// 失败的整条插入语句应回滚

assert.equal(
  get(
    `SELECT COUNT(*) AS total
     FROM chapters
     WHERE id IN (?, ?)`,
    cycleA,
    cycleB
  ).total,
  0
)

// 知识点

const functionPoint = add(
  "knowledge_points",
  "FUNCTION",
  "函数",
  { subject_id: math }
)

const quadraticPoint = add(
  "knowledge_points",
  "QUADRATIC",
  "二次函数",
  {
    subject_id: math,
    parent_id: functionPoint
  }
)

const physicsPoint = add(
  "knowledge_points",
  "FORCE",
  "力",
  { subject_id: physics }
)

// 知识点循环应失败

assert.throws(
  () => run(
    `UPDATE knowledge_points
     SET parent_id = ?
     WHERE id = ?`,
    quadraticPoint,
    functionPoint
  ),
  /knowledge_point_cycle/
)

// 跨学科父子知识点应失败

assert.throws(
  () => add(
    "knowledge_points",
    "INVALID_POINT",
    "错误知识点",
    {
      subject_id: math,
      parent_id: physicsPoint
    }
  ),
  /FOREIGN KEY constraint failed/i
)

function linkPoint(chapterId, pointId, subjectId) {
  run(
    `INSERT INTO chapter_knowledge_points
     (
       chapter_id,
       knowledge_point_id,
       subject_id,
       created_at
     )
     VALUES (?, ?, ?, ?)`,
    chapterId,
    pointId,
    subjectId,
    now
  )
}

// 不同教材可以共享知识点

linkPoint(chapterA1, quadraticPoint, math)
linkPoint(chapterB, quadraticPoint, math)

assert.equal(
  get(
    `SELECT COUNT(*) AS total
     FROM chapter_knowledge_points
     WHERE knowledge_point_id = ?`,
    quadraticPoint
  ).total,
  2
)

// 重复映射应失败

assert.throws(
  () => linkPoint(chapterA1, quadraticPoint, math),
  /UNIQUE constraint failed/i
)

// 跨学科章节知识点关联应失败

assert.throws(
  () => linkPoint(chapterA1, physicsPoint, math),
  /FOREIGN KEY constraint failed/i
)

// 已有关联的知识点不能直接删除

assert.throws(
  () => run(
    "DELETE FROM knowledge_points WHERE id = ?",
    quadraticPoint
  ),
  /FOREIGN KEY constraint failed/i
)

// 作答类型、业务题型及内容特征

add(
  "answer_types",
  "SINGLE_CHOICE",
  "单项选择"
)

add(
  "question_types",
  "FUNCTION_GENERAL",
  "函数综合题",
  { subject_id: math }
)

add(
  "content_features",
  "CALCULATION",
  "计算"
)

// 难度等级

add(
  "difficulty_levels",
  "MEDIUM",
  "中等",
  { level_no: 30 }
)

assert.throws(
  () => add(
    "difficulty_levels",
    "INVALID_LEVEL",
    "错误难度",
    { level_no: 0 }
  ),
  /CHECK constraint failed/i
)

// 标签分类与标签

const category = add(
  "tag_categories",
  "TEACHING",
  "教学用途"
)

add(
  "tags",
  null,
  "课堂例题",
  {
    category_id: category,
    color: "#2563EB"
  }
)

// 同一分类的重名标签应失败

assert.throws(
  () => add(
    "tags",
    null,
    "课堂例题",
    { category_id: category }
  ),
  /UNIQUE constraint failed/i
)

// 未分类的重名标签应失败

add("tags", null, "重点题")

assert.throws(
  () => add("tags", null, "重点题"),
  /UNIQUE constraint failed/i
)

// 非法颜色应失败

assert.throws(
  () => add(
    "tags",
    null,
    "颜色测试",
    { color: "invalid" }
  ),
  /CHECK constraint failed/i
)

// 来源类型与题目来源

const sourceType = add(
  "source_types",
  "TEXTBOOK",
  "教材"
)

add(
  "sources",
  null,
  "九年级数学上册",
  {
    source_type_id: sourceType,
    textbook_id: bookA,
    source_year: 2025
  }
)

// 停用不会破坏原有映射

run(
  `UPDATE knowledge_points
   SET is_enabled = 0, updated_at = ?
   WHERE id = ?`,
  Date.now(),
  quadraticPoint
)

assert.equal(
  get(
    `SELECT COUNT(*) AS total
     FROM chapter_knowledge_points
     WHERE knowledge_point_id = ?`,
    quadraticPoint
  ).total,
  2
)

// 数据库完整性检查

assert.equal(
  db.prepare("PRAGMA foreign_key_check").all().length,
  0
)

assert.equal(
  get("PRAGMA integrity_check").integrity_check,
  "ok"
)

db.close()

console.log("EQB-005-B 数据库验收通过")
保存上述两个文件后，可以通过以下命令运行独立验证。
<BASH>node 005b_education_foundation.test.mjs
脚本预期在全部断言通过后输出：
<TEXT>EQB-005-B 数据库验收通过
当前验证状态为待执行。 脚本包含正常数据写入和错误数据拦截测试，尚无实际运行结果。

十八、正式业务验收标准
18.1 基础教育数据验收
测试编号验收内容预期结果BASE-001新增学段保存成功BASE-002新增重复学段编码阻止保存BASE-003同一学科关联多个学段保存成功BASE-004重复关联学段及学科阻止保存BASE-005增加年级保存成功BASE-006初中教材关联高中年级阻止保存BASE-007删除已有年级的学段阻止删除BASE-008停用学段已有关联保留BASE-009增加自定义学科保存成功BASE-010调整年级排列顺序按新顺序显示
18.2 教材管理验收
测试编号验收内容预期结果BOOK-001新增教材版本保存成功BOOK-002同名教材不同修订版本分别保存BOOK-003新增自定义册别保存成功BOOK-004创建实际教材保存成功BOOK-005重复建立同一教材组合阻止保存BOOK-006不同版本建立同一年级教材保存成功BOOK-007删除已有章节的教材阻止删除BOOK-008停用旧版教材既有数据保留
18.3 章节及知识点验收
测试编号验收内容预期结果TREE-001创建根章节保存成功TREE-002创建多级章节保存成功TREE-003移动同一教材内的章节保存成功TREE-004设置自身为父章节阻止保存TREE-005将后代章节设置为父章节阻止保存TREE-006跨教材建立父子关系阻止保存TREE-007创建多级知识点保存成功TREE-008知识点循环关联阻止保存TREE-009跨学科建立父子知识点阻止保存TREE-010不同教材共享知识点保存成功TREE-011章节关联多个知识点保存成功TREE-012重复建立章节知识点关联阻止保存TREE-013数学章节关联物理知识点阻止保存TREE-014查询全部后代章节返回完整结果TREE-015查询知识点完整路径返回正确路径TREE-016删除已有子章节的章节阻止删除
18.4 分类及来源验收
测试编号验收内容预期结果CLASS-001新增业务题型保存成功CLASS-002不同学科使用相同题型编码允许CLASS-003同一学科重复题型编码阻止保存CLASS-004增加内容特征保存成功CLASS-005新增难度等级保存成功CLASS-006重复难度排序等级阻止保存CLASS-007新增标签分类保存成功CLASS-008同分类重复标签名称阻止保存CLASS-009不同分类使用相同标签名称允许CLASS-010未分类标签名称重复阻止保存CLASS-011创建题目来源保存成功CLASS-012来源关联教材保存成功CLASS-013非法年份或标签颜色阻止保存
本轮共提出47项业务验收标准，其中一部分已经写入独立验收脚本，其余涉及界面、应用服务或后续题目数据模型的项目将在对应工程阶段验证。

十九、与后续核心题目数据库的接口约定
根据本轮18张基础数据表，EQB-005-C核心题目模块需要使用以下基础数据引用。
基础数据题目中的关联方式数量关系学科所属学科ID一个主章节主章节ID一个关联章节独立关联表多个知识点独立关联表多个作答类型作答类型ID每个作答单元一个业务题型业务题型ID建议一个主要题型内容特征独立关联表多个难度等级难度等级ID一个标签独立关联表多个来源独立关联表可支持多个
19.1 后续题目逻辑结构预览
<TEXT>题目身份 questions
│
├── 题目UUID
├── 题目业务编号
├── 当前正式版本
├── 创建时间
├── 修改时间
└── 回收站状态

题目正式版本 question_versions
│
├── 基础分类
│   ├── 学科ID
│   ├── 主章节ID
│   ├── 关联章节
│   ├── 知识点
│   ├── 业务题型
│   ├── 难度等级
│   ├── 内容特征
│   ├── 标签
│   └── 来源
│
├── 主题目
│   ├── 题干
│   ├── 作答类型
│   ├── 默认分值
│   ├── 选项
│   ├── 多个答案
│   └── 多种解法
│
├── 一级独立子题
│   ├── 子题1
│   │   ├── 子题题干
│   │   ├── 作答类型
│   │   ├── 分值
│   │   ├── 选项
│   │   ├── 答案
│   │   └── 解法
│   │
│   └── 子题2
│       ├── 子题题干
│       ├── 作答类型
│       ├── 分值
│       ├── 选项
│       ├── 答案
│       └── 解法
│
├── 数学内容
│   ├── 数学公式
│   ├── 图片资源
│   ├── 几何图形
│   └── 函数图像
│
└── 版本信息
    ├── 版本号
    ├── 修改说明
    ├── 分类信息快照
    ├── 资源引用
    ├── 版本锁定
    └── 创建时间
该结构将在下一节进一步规范化。

二十、本轮设计决策及需要保留的设计假设
本轮没有重新提出Q01～Q30中已经确认的需求选项。
以下是为落实已确认需求而采用的详细技术设计建议，暂不视为用户额外确认的新需求。
编号设计事项本轮采用的方案DB-B01实体主键TEXT类型UUIDDB-B02学段学科关系多对多独立关联表DB-B03教材修订不同修订版本分别建档DB-B04教材唯一性年级、学科、修订版本及册别组合唯一DB-B05章节数据结构邻接表树形结构DB-B06知识点管理范围同一学科内跨教材共享DB-B07知识点层级多级知识点树DB-B08目录循环保护递归CTE及数据库触发器DB-B09内容特征全局共享特征库DB-B10难度等级五级初始化，支持自定义DB-B11标签管理全局标签及可选分类DB-B12来源管理来源资料与题目具体位置分离DB-B13基础数据删除引用保护及停用机制DB-B14历史名称保存后续正式版本保存必要分类快照DB-B15SQLite表模式STRICT严格类型模式
如果未来发现某项技术设计与实际教学工作存在冲突，可以在正式建库前进行局部调整，不会影响已经确认的总体需求方向。

二十一、EQB-005数据库设计阶段进度
阶段编号设计内容当前状态EQB-005-A数据库总体架构及规范化评审🟡 初步设计已形成EQB-005-B基础教育数据模型🟢 详细设计稿已形成EQB-005-C核心题目数据模型🟡 下一专项EQB-005-D数学内容及附件资源模型⬜ 待进行EQB-005-E历史版本及回收站模型⬜ 待进行EQB-005-F试卷、排版及答题卡模型⬜ 待进行EQB-005-G文档任务及数据维护模型⬜ 待进行EQB-005-H全文检索及性能优化⬜ 待进行EQB-005-I数据库事务及升级机制⬜ 待进行EQB-005-J数据库最终汇总及验收⬜ 待进行
21.1 本轮设计成果汇总
成果数量或状态基础业务设计对象14类数据表18张实体表16张关联表2张显式索引14个目录防环触发器4个常用业务查询SQL8组业务验收标准47项数据库建表SQL已编写独立内存验收脚本已编写数据库实际建表尚未执行自动化测试尚未执行大规模性能验证尚未执行
本轮18张数据表是对既有候选设计的规范化结果，不能直接与此前64张候选表相加。最终数据表数量将在EQB-005-J进行去重及汇总。

二十二、下一阶段 EQB-005-C 核心题目数据模型详细设计
下一专项将进入整个EduQuestionBank系统最核心的数据库结构。
22.1 重点设计内容
编号设计对象需要解决的问题C01题目身份UUID、业务编号、当前版本及回收站状态C02题目正式版本完整内容保存及版本管理C03主题目题干、作答类型、分值及题目结构C04一级独立子题独立题干、答案、分值及排序C05选择题选项单选、多选、图片选项及公式选项C06填空题结构多个填空位置及各空独立答案C07正确答案标准答案及多个可接受答案C08独立解法第一种解法、第二种解法及其他解法C09解题步骤文字、公式、图形及分步说明C10题目章节关联一个主章节及多个关联章节C11题目知识点关联多知识点分类C12题目内容特征关联计算、证明及作图等多特征C13题目标签关联多标签管理C14题目来源关联来源资料、原题号及原始页码C15题目个人属性收藏、重点标记及个人管理信息C16重复题检查内容摘要及相似性检查基础C17正式保存事务一次保存中所有关联数据的一致性
22.2 下一阶段最重要的技术问题
核心题目模型需要同时满足以下已经确认的需求。

10万～50万道题目的容量规划。
主题目及一级独立子题。
一个主章节及多个关联章节。
多个参考答案。
多种独立解法。
数学公式及可编辑图形。
完整历史版本。
题目回收站。
试卷独立快照。
不可变附件资源。
Word批量导入。
全文检索及多条件组合查询。
独立题库交换包。
选择性备份恢复。