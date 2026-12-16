第一部分　EQB-010-A 工程基础环境搭建
一、正式确定项目开发目录
建议将项目统一放置在非系统盘，例如D盘。
<TEXT>D:\EduQuestionBank
如果你的电脑没有D盘，也可以使用：
<TEXT>C:\Projects\EduQuestionBank
为了方便后续说明，下面统一按照D盘路径进行配置。
1.1 第一阶段工程目录
<TEXT>D:\EduQuestionBank
│
├── docs\
│   ├── requirements\
│   ├── architecture\
│   ├── database\
│   ├── ui\
│   └── decisions\
│
├── database\
│   ├── migrations\
│   │   ├── 0001_education_foundation.sql
│   │   └── 0002_question_core.sql
│   │
│   ├── seeds\
│   ├── queries\
│   └── tests\
│
├── scripts\
│   ├── init-db.mjs
│   └── test-question.mjs
│
├── src\
│   ├── main\
│   ├── preload\
│   ├── renderer\
│   ├── application\
│   ├── domain\
│   ├── infrastructure\
│   └── shared\
│
├── tests\
│   ├── unit\
│   ├── integration\
│   └── e2e\
│
├── resources\
│   ├── icons\
│   ├── fonts\
│   └── templates\
│
├── dev-data\
│   ├── database\
│   ├── resources\
│   ├── backups\
│   ├── cache\
│   ├── logs\
│   └── temp\
│
├── package.json
├── .gitignore
├── README.md
└── AGENTS.md
其中：





















































目录用途docs项目需求、技术设计及数据库文档database/migrations数据库建表及升级脚本database/seeds初始化基础数据database/queries常用SQL查询database/tests数据库专项测试scripts工程初始化和辅助工具src正式程序源代码tests自动化测试resources程序内置图标、字体及模板dev-data本地开发测试数据AGENTS.md后续Codex开发规范
这里的 dev-data 仅供开发测试使用。
正式发布的软件依然遵守Q04已经确认的要求：程序与用户题库数据分离，允许用户自定义数据目录。

二、安装开发环境
2.1 建议安装的软件








































软件用途必要性Node.js 24 LTSJavaScript、TypeScript及工程运行环境必须Visual Studio Code代码编辑推荐Git版本管理推荐DB Browser for SQLite可视化管理SQLite数据库强烈推荐Codex后续辅助开发推荐Microsoft Word后续Word兼容性验证后续需要
官方下载地址：

Node.js：https://nodejs.org/
Visual Studio Code：https://code.visualstudio.com/
Git：https://git-scm.com/
DB Browser for SQLite：https://sqlitebrowser.org/

本轮暂时不需要安装Electron、Vue及数学公式编辑器等依赖。
先把数据库核心结构搭建并验证完成，避免尚未验证的数据模型与前端工程相互耦合。
2.2 检查Node.js环境
安装完成后，打开Windows PowerShell。
依次执行：
<POWERSHELL>node -v
<POWERSHELL>npm -v
<POWERSHELL>git --version
Node.js建议显示：
<TEXT>v24.x.x
继续执行以下命令，检查Node.js内置SQLite模块。
<POWERSHELL>node -e "const {DatabaseSync}=require('node:sqlite');const db=new DatabaseSync(':memory:');console.log(db.prepare('SELECT sqlite_version() AS version').get());db.close()"
正常情况下将输出当前SQLite版本号。
如果出现SQLite实验性功能提示，可以先记录，该提示不一定影响本轮数据库原型验证。

三、一键建立项目目录
打开PowerShell，将下面所有命令复制进去执行。
<POWERSHELL>$ProjectRoot = "D:\EduQuestionBank"

New-Item `
    -ItemType Directory `
    -Force `
    -Path $ProjectRoot | Out-Null

Set-Location $ProjectRoot

$Directories = @(
    "docs\requirements",
    "docs\architecture",
    "docs\database",
    "docs\ui",
    "docs\decisions",

    "database\migrations",
    "database\seeds",
    "database\queries",
    "database\tests",

    "scripts",

    "src\main",
    "src\preload",
    "src\renderer",
    "src\application",
    "src\domain",
    "src\infrastructure",
    "src\shared",

    "tests\unit",
    "tests\integration",
    "tests\e2e",

    "resources\icons",
    "resources\fonts",
    "resources\templates",

    "dev-data\database",
    "dev-data\resources",
    "dev-data\backups",
    "dev-data\cache",
    "dev-data\logs",
    "dev-data\temp"
)

foreach ($Directory in $Directories) {
    New-Item `
        -ItemType Directory `
        -Force `
        -Path $Directory | Out-Null
}

Write-Host ""
Write-Host "EduQuestionBank project directory created."
Write-Host "Project root: $ProjectRoot"
Write-Host ""
执行完成后，打开文件资源管理器，检查：
<TEXT>D:\EduQuestionBank
或者执行：
<POWERSHELL>tree /F
查看已经建立的目录结构。
如果已经安装VS Code，可以执行：
<POWERSHELL>code .
直接打开工程。

四、建立工程配置文件
4.1 package.json
在项目根目录创建文件：
<TEXT>D:\EduQuestionBank\package.json
文件内容：
<JSON>{
  "name": "edu-question-bank",
  "version": "0.1.0",
  "private": true,
  "description": "EduQuestionBank 教育题库管理系统",
  "type": "module",
  "engines": {
    "node": ">=24.0.0"
  },
  "scripts": {
    "db:init": "node scripts/init-db.mjs",
    "db:test": "node scripts/test-question.mjs",
    "db:setup": "npm run db:init && npm run db:test"
  }
}
本轮使用Node.js内置的SQLite执行数据库验证，暂时没有第三方依赖。
这并不代表最终Electron工程已经确定使用该SQLite驱动。正式驱动将在Electron兼容性原型验证后确定。
4.2 .gitignore
在项目根目录创建：
<TEXT>.gitignore
内容如下：
<GITIGNORE># Dependencies
node_modules/

# Build outputs
dist/
out/
release/
build/
coverage/

# Local development data
dev-data/

# SQLite databases
*.db
*.db-wal
*.db-shm
*.sqlite
*.sqlite-wal
*.sqlite-shm
*.sqlite3
*.sqlite3-wal
*.sqlite3-shm

# Local backups
*.eqbbackup
*.eqbpack

# Logs
*.log

# Environment
.env
.env.local

# Temporary files
*.tmp
*.temp

# Operating system
.DS_Store
Thumbs.db
Desktop.ini

# IDE local settings
.idea/
注意，数据库建表脚本也就是 .sql 文件需要纳入版本管理，不要忽略。
4.3 初始化Git仓库
在项目根目录执行：
<POWERSHELL>git init
目前不需要连接远程仓库。

五、建立第一份数据库迁移文件
将上一节《EQB-005-B 基础教育数据模型及数据库表结构详细设计》中的第十二章完整建表SQL保存为：
<TEXT>D:\EduQuestionBank\database\migrations\0001_education_foundation.sql
为了兼容本次统一的数据库迁移执行程序，保存时需要做一个小调整。
删除上一节SQL开头的以下两条语句：
<SQL>PRAGMA foreign_keys = ON;

BEGIN IMMEDIATE;
同时删除最后的：
<SQL>COMMIT;
保留18张数据表、14个显式索引及4个触发器的全部定义。
原因是本次将由统一的数据库初始化程序负责连接配置、事务提交及迁移版本登记，避免出现重复开启事务的问题。

第二部分　EQB-005-C 核心题目数据库详细设计 V1.0
六、核心题目总体架构
6.1 最终推荐存储方案
综合已经确认的30项初始决策，本轮建议使用：

题目身份表 + 不可变正式版本 + 版本分类关联表 + 结构化内容JSON + 独立不可变资源库。

也就是关系型数据与结构化文档相结合的混合存储架构。
6.2 为什么选择混合存储
假设有一道数学综合题：
<TEXT>已知二次函数 y=x²-4x+3。

（1）求该函数图象的顶点坐标。

（2）求该函数图象与x轴的交点坐标。

（3）画出该函数的大致图象。
这道题可能包含：

一段主题干。
一个数学公式。
三个独立子题。
三个子题分值。
多个参考答案。
多种独立解法。
多张几何图形或函数图像。
多个知识点。
多个章节关联。
多个标签。
多个历史版本。

如果所有文字段落、公式节点、解题步骤、选项和填空位置全部拆分为独立数据库表，会增加版本复制、内容组装、试卷快照及Word转换的复杂度。
因此，建议按照数据用途分别存储。

















































































































业务数据存储方式题目UUID独立关系表题目编号独立字段当前版本号独立字段回收站状态独立字段学科外键主章节外键关联章节独立关联表知识点独立关联表业务题型外键难度外键标签独立关联表来源独立关联表题干富文本版本化JSON主题目结构版本化JSON子题结构版本化JSON选项版本化JSON填空位置版本化JSON正确答案版本化JSON多种解法版本化JSON解题步骤版本化JSONLaTeX公式源码JSON文档节点图片独立资源文件几何图形独立不可变资源函数图像独立不可变资源资源引用关系独立关联表全文检索独立可重建索引

七、题目数据的五个层次
#mermaid-1797384660688{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;fill:#333;}#mermaid-1797384660688 .error-icon{fill:#552222;}#mermaid-1797384660688 .error-text{fill:#552222;stroke:#552222;}#mermaid-1797384660688 .edge-thickness-normal{stroke-width:1px;}#mermaid-1797384660688 .edge-thickness-thick{stroke-width:3.5px;}#mermaid-1797384660688 .edge-pattern-solid{stroke-dasharray:0;}#mermaid-1797384660688 .edge-thickness-invisible{stroke-width:0;fill:none;}#mermaid-1797384660688 .edge-pattern-dashed{stroke-dasharray:3;}#mermaid-1797384660688 .edge-pattern-dotted{stroke-dasharray:2;}#mermaid-1797384660688 .marker{fill:#333333;stroke:#333333;}#mermaid-1797384660688 .marker.cross{stroke:#333333;}#mermaid-1797384660688 svg{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;}#mermaid-1797384660688 p{margin:0;}#mermaid-1797384660688 .label{font-family:"trebuchet ms",verdana,arial,sans-serif;color:#333;}#mermaid-1797384660688 .cluster-label text{fill:#333;}#mermaid-1797384660688 .cluster-label span{color:#333;}#mermaid-1797384660688 .cluster-label span p{background-color:transparent;}#mermaid-1797384660688 .label text,#mermaid-1797384660688 span{fill:#333;color:#333;}#mermaid-1797384660688 .node rect,#mermaid-1797384660688 .node circle,#mermaid-1797384660688 .node ellipse,#mermaid-1797384660688 .node polygon,#mermaid-1797384660688 .node path{fill:#ECECFF;stroke:#9370DB;stroke-width:1px;}#mermaid-1797384660688 .rough-node .label text,#mermaid-1797384660688 .node .label text,#mermaid-1797384660688 .image-shape .label,#mermaid-1797384660688 .icon-shape .label{text-anchor:middle;}#mermaid-1797384660688 .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#mermaid-1797384660688 .rough-node .label,#mermaid-1797384660688 .node .label,#mermaid-1797384660688 .image-shape .label,#mermaid-1797384660688 .icon-shape .label{text-align:center;}#mermaid-1797384660688 .node.clickable{cursor:pointer;}#mermaid-1797384660688 .root .anchor path{fill:#333333!important;stroke-width:0;stroke:#333333;}#mermaid-1797384660688 .arrowheadPath{fill:#333333;}#mermaid-1797384660688 .edgePath .path{stroke:#333333;stroke-width:2.0px;}#mermaid-1797384660688 .flowchart-link{stroke:#333333;fill:none;}#mermaid-1797384660688 .edgeLabel{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384660688 .edgeLabel p{background-color:rgba(232,232,232, 0.8);}#mermaid-1797384660688 .edgeLabel rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384660688 .labelBkg{background-color:rgba(232, 232, 232, 0.5);}#mermaid-1797384660688 .cluster rect{fill:#ffffde;stroke:#aaaa33;stroke-width:1px;}#mermaid-1797384660688 .cluster text{fill:#333;}#mermaid-1797384660688 .cluster span{color:#333;}#mermaid-1797384660688 div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:12px;background:hsl(80, 100%, 96.2745098039%);border:1px solid #aaaa33;border-radius:2px;pointer-events:none;z-index:100;}#mermaid-1797384660688 .flowchartTitleText{text-anchor:middle;font-size:18px;fill:#333;}#mermaid-1797384660688 rect.text{fill:none;stroke-width:0;}#mermaid-1797384660688 .icon-shape,#mermaid-1797384660688 .image-shape{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384660688 .icon-shape p,#mermaid-1797384660688 .image-shape p{background-color:rgba(232,232,232, 0.8);padding:2px;}#mermaid-1797384660688 .icon-shape rect,#mermaid-1797384660688 .image-shape rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384660688 :root{--mermaid-font-family:"trebuchet ms",verdana,arial,sans-serif;}第一层：题目身份questions第二层：正式历史版本question_versions第三层：结构化题目内容content_json第四层：分类及业务关联章节、知识点、标签、来源第五层：不可变附件资源图片、公式图形、几何资源主题干独立子题选项及填空多个答案多种解法
7.1 题目身份
一道题在系统中拥有永久稳定的身份。
<TEXT>题目ID：550e8400-e29b-41d4-a716-446655440000

题目编号：Q-00000001
即使题目修改100次，其题目ID也保持不变。
7.2 题目正式版本
每次正式保存有效修改时建立新的正式版本。
<TEXT>Q-00000001
│
├── V1  初始录入
├── V2  修改题干
├── V3  增加第二种解法
├── V4  增加函数图像
└── V5  修改第三小问
题目身份始终指向当前正式版本。
7.3 当前版本恢复
用户将V2恢复为当前版本时：
<TEXT>Q-00000001
│
├── V1
├── V2 ──────────────┐
├── V3               │
├── V4               │
├── V5               │
└── V6  ←────────────┘
        从V2恢复
恢复时生成V6，不覆盖V3、V4及V5。
满足已经确认的数据保护原则DP-03。

八、本轮核心数据库表清单
结合混合存储方案，本轮先建立9张核心数据表及1个查询视图。




























































编号数据表名称中文名称C01questions题目身份表C02question_versions题目正式版本表C03question_version_chapters题目关联章节表C04question_version_knowledge_points题目知识点关联表C05question_version_features题目内容特征关联表C06question_version_tags题目标签关联表C07question_version_sources题目来源关联表C08question_user_states题目个人管理属性表C09question_version_controls题目版本锁定控制表CV01current_questions当前题目查询视图
以下结构将在后续专项补充。





































数据对象所属设计阶段题目资源引用表EQB-005-D图片及绘图资源表EQB-005-D历史版本清理与恢复任务EQB-005-E试卷独立题目快照EQB-005-F编辑草稿及自动保存EQB-005-G全文检索索引EQB-005-H数据库完整迁移机制EQB-005-I
采用这样的划分，可以先建立题目核心业务结构，避免其他模块尚未设计完成时增加不必要的依赖。

九、C01 questions 题目身份表
这是整个题库系统的核心身份表。
9.1 数据字段





















































字段名称类型非空说明idTEXT是题目UUIDquestion_noTEXT是题目业务编号current_version_noINTEGER是当前正式版本号created_atINTEGER是创建时间updated_atINTEGER是修改时间deleted_atINTEGER否回收站删除时间deletion_reasonTEXT否删除原因
9.2 题目编号建议
<TEXT>Q-00000001
Q-00000002
Q-00000003
Q-00000004
采用8位数字编号，可以满足已经确认的10万～50万题容量目标，并预留较大扩展空间。
后续题库交换时，以UUID识别题目身份。不同题库出现相同业务编号时，可以重新分配本地业务编号。
9.3 回收站状态

















deleted_at含义NULL正常题目有时间戳已进入回收站
进入回收站时只更新身份表，不修改正式版本内容。

十、C02 question_versions 题目正式版本表
10.1 完整字段设计











































































































字段名称SQLite类型非空说明idTEXT是版本UUIDquestion_idTEXT是所属题目IDversion_noINTEGER是版本顺序号subject_idTEXT是学科IDprimary_chapter_idTEXT是主章节IDanswer_type_idTEXT是主题目作答类型question_type_idTEXT否业务题型difficulty_idTEXT否难度等级score_unitsINTEGER是默认分值，单位0.01分schema_versionINTEGER是题目JSON结构版本content_jsonTEXT是完整题目内容classification_snapshot_jsonTEXT是分类历史快照content_hashTEXT是内容摘要revision_noteTEXT否修改说明restored_from_version_noINTEGER否恢复来源版本号created_atINTEGER是版本创建时间
10.2 默认分值存储方式









































实际分值score_units0.5分501分1001.5分1503分3005分50010分100012分120015分1500
组合题的总分需要与各个独立子题分值相加结果一致。
10.3 不可变版本原则
正式版本一旦建立：

不直接修改历史题干。
不直接修改历史答案。
不直接覆盖历史图片。
不直接修改历史分值。
不直接修改历史解法。
修改内容时增加新版本。
锁定版本通过独立控制表实现。

数据库将阻止对正式版本主记录的普通 UPDATE 操作。版本关联集合的封存、历史清理权限及资源检查将在EQB-005-E进一步完善。

十一、主题目及子题结构化文档设计
这部分将直接影响未来题目编辑器、Word导入、Word导出、PDF打印及试卷快照。
11.1 统一题目文档结构
<TEXT>QuestionDocument
│
├── schemaVersion
│
├── root
│   ├── id
│   ├── answerType
│   ├── scoreUnits
│   ├── stem
│   ├── options
│   ├── blanks
│   ├── answers
│   └── solutions
│
└── subQuestions
    ├── 第一小题
    ├── 第二小题
    └── 第三小题
严格遵守Q08已经确认的结构：
主题目 + 一级独立子题。
子题本身不能继续包含子题。
11.2 文档基本节点
数学富文本采用结构化节点，而不是直接将全部内容保存为HTML。
例如：
<JSON>{
  "type": "paragraph",
  "content": [
    {
      "type": "text",
      "text": "已知二次函数"
    },
    {
      "type": "mathInline",
      "latex": "y=x^2-4x+3"
    },
    {
      "type": "text",
      "text": "，求该函数的顶点坐标。"
    }
  ]
}
建议第一版支持以下内容节点。

































































节点名称中文含义paragraph段落text普通文本mathInline行内数学公式mathBlock独立数学公式image图片geometry可编辑几何图形functionGraph函数图像table表格tableRow表格行tableCell表格单元格hardBreak换行blank填空位置orderedList有序列表bulletList无序列表
数学公式的源码将完整保留，为未来实现LaTeX编辑、公式可视化编辑及Word原生公式转换提供基础。

十二、普通选择题JSON完整示例
例如：

若 $x+2=5$，则 $x$ 的值是（　　）。
A. 1　　B. 2　　C. 3　　D. 4

对应的结构化题目文档如下。
<JSON>{
  "schemaVersion": 1,
  "root": {
    "id": "root",
    "answerType": "SINGLE_CHOICE",
    "scoreUnits": 300,
    "stem": [
      {
        "type": "paragraph",
        "content": [
          {
            "type": "text",
            "text": "若"
          },
          {
            "type": "mathInline",
            "latex": "x+2=5"
          },
          {
            "type": "text",
            "text": "，则"
          },
          {
            "type": "mathInline",
            "latex": "x"
          },
          {
            "type": "text",
            "text": "的值是（　　）。"
          }
        ]
      }
    ],
    "options": [
      {
        "id": "opt-1",
        "content": [
          {
            "type": "mathInline",
            "latex": "1"
          }
        ]
      },
      {
        "id": "opt-2",
        "content": [
          {
            "type": "mathInline",
            "latex": "2"
          }
        ]
      },
      {
        "id": "opt-3",
        "content": [
          {
            "type": "mathInline",
            "latex": "3"
          }
        ]
      },
      {
        "id": "opt-4",
        "content": [
          {
            "type": "mathInline",
            "latex": "4"
          }
        ]
      }
    ],
    "blanks": [],
    "answers": [
      {
        "id": "answer-1",
        "kind": "choice",
        "optionIds": [
          "opt-3"
        ]
      }
    ],
    "solutions": [
      {
        "id": "solution-1",
        "title": "移项法",
        "steps": [
          {
            "type": "mathBlock",
            "latex": "x=5-2=3"
          }
        ]
      }
    ]
  },
  "subQuestions": []
}
12.1 为什么正确答案使用选项ID
正确答案保存：
<JSON>{
  "optionIds": ["opt-3"]
}
界面根据选项当前排列顺序生成A、B、C、D。
这样即使教师调整选项顺序，也能够根据选项内部ID找到原有正确答案，减少答案错位问题。

十三、多种独立解法设计
以一道一元二次方程题为例：

解方程：$x^2-5x+6=0$。

参考答案：
$$
x_1=2,\quad x_2=3
$$
可以保存三种解法。
解法一：因式分解法
$$
x^2-5x+6=0
$$
$$
(x-2)(x-3)=0
$$
$$
x_1=2,\quad x_2=3
$$
解法二：公式法
$$
\Delta=(-5)^2-4\times1\times6=1
$$
$$
x=\frac{5\pm1}{2}
$$
$$
x_1=2,\quad x_2=3
$$
解法三：配方法
$$
x^2-5x=-6
$$
$$
\left(x-\frac52\right)^2=\frac14
$$
$$
x_1=2,\quad x_2=3
$$
数据库中 solutions 以独立数组保存。
<JSON>{
  "solutions": [
    {
      "id": "solution-1",
      "title": "因式分解法",
      "steps": [
        {
          "type": "mathBlock",
          "latex": "(x-2)(x-3)=0"
        },
        {
          "type": "mathBlock",
          "latex": "x_1=2,\\quad x_2=3"
        }
      ]
    },
    {
      "id": "solution-2",
      "title": "公式法",
      "steps": [
        {
          "type": "mathBlock",
          "latex": "\\Delta=25-24=1"
        },
        {
          "type": "mathBlock",
          "latex": "x=\\frac{5\\pm1}{2}"
        }
      ]
    },
    {
      "id": "solution-3",
      "title": "配方法",
      "steps": [
        {
          "type": "mathBlock",
          "latex": "\\left(x-\\frac52\\right)^2=\\frac14"
        },
        {
          "type": "mathBlock",
          "latex": "x_1=2,\\quad x_2=3"
        }
      ]
    }
  ]
}
未来Word及PDF导出模块可以选择：

仅导出题目。
导出题目及参考答案。
导出题目及第一种解法。
导出题目及全部解法。
单独导出教师版答案解析。


十四、其他核心关联数据表设计
14.1 C03 题目关联章节表
<TEXT>question_version_chapters

























字段类型说明version_idTEXT题目版本IDchapter_idTEXT章节IDsubject_idTEXT共同所属学科
主章节已经在 question_versions 中独立保存。
此表仅保存额外关联章节。
例如：
<TEXT>某一道二次函数综合题

主章节
└── 二次函数的图象和性质

关联章节
├── 一元二次方程
├── 平面直角坐标系
└── 一元二次不等式
允许不同教材版本中的同学科章节进行关联。
14.2 C04 题目知识点关联表
<TEXT>question_version_knowledge_points

























字段类型说明version_idTEXT题目版本IDknowledge_point_idTEXT知识点IDsubject_idTEXT所属学科
同一道题允许关联多个知识点。
14.3 C05 题目内容特征关联表
<TEXT>question_version_features




















字段类型说明version_idTEXT题目版本IDfeature_idTEXT内容特征ID
例如：
<TEXT>计算 + 证明 + 作图 + 综合
14.4 C06 题目标签关联表
<TEXT>question_version_tags




















字段类型说明version_idTEXT题目版本IDtag_idTEXT标签ID
允许一道题拥有任意多个标签。
14.5 C07 题目来源关联表
<TEXT>question_version_sources








































字段类型说明version_idTEXT题目版本IDsource_idTEXT来源IDoriginal_question_noTEXT原始题号page_referenceTEXT页码或页码范围is_primaryINTEGER是否主要来源notesTEXT备注
每个正式版本最多允许一个主要来源。
14.6 C08 题目个人管理属性表
<TEXT>question_user_states



































字段类型说明question_idTEXT题目IDis_favoriteINTEGER是否收藏is_importantINTEGER是否重点题personal_noteTEXT个人备注updated_atINTEGER修改时间
个人收藏、重点标记及个人备注不直接改变正式题目内容，因此不需要每次创建新的题目正式版本。
14.7 C09 题目版本锁定控制表
<TEXT>question_version_controls






























字段类型说明version_idTEXT正式版本IDis_lockedINTEGER是否锁定lock_noteTEXT锁定说明updated_atINTEGER最后操作时间
锁定版本后，后续历史清理业务不得删除该版本。

第三部分　可以直接建立的核心题目数据库
十五、创建第二份数据库迁移文件
请在以下位置创建文件：
<TEXT>D:\EduQuestionBank\database\migrations\0002_question_core.sql
将以下SQL全部复制进去。
<SQL>-- ============================================================
-- EduQuestionBank
-- Migration 0002
-- Core Question Model
-- ============================================================

-- C01 题目身份表

CREATE TABLE questions (
    id TEXT PRIMARY KEY
        CHECK(length(id) = 36),

    question_no TEXT NOT NULL UNIQUE
        CHECK(trim(question_no) <> ''),

    current_version_no INTEGER NOT NULL
        CHECK(current_version_no >= 1),

    created_at INTEGER NOT NULL,

    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    deleted_at INTEGER,

    deletion_reason TEXT,

    CHECK(
        deleted_at IS NOT NULL
        OR deletion_reason IS NULL
    ),

    FOREIGN KEY(id, current_version_no)
        REFERENCES question_versions(
            question_id,
            version_no
        )
        DEFERRABLE INITIALLY DEFERRED
) STRICT;


CREATE INDEX idx_questions_active_updated
ON questions(updated_at DESC, id)
WHERE deleted_at IS NULL;


CREATE INDEX idx_questions_deleted
ON questions(deleted_at DESC, id)
WHERE deleted_at IS NOT NULL;


-- ============================================================
-- C02 题目正式版本
-- ============================================================

CREATE TABLE question_versions (
    id TEXT PRIMARY KEY
        CHECK(length(id) = 36),

    question_id TEXT NOT NULL,

    version_no INTEGER NOT NULL
        CHECK(version_no > 0),

    subject_id TEXT NOT NULL,

    primary_chapter_id TEXT NOT NULL,

    answer_type_id TEXT NOT NULL,

    question_type_id TEXT,

    difficulty_id TEXT,

    score_units INTEGER NOT NULL DEFAULT 0
        CHECK(score_units >= 0),

    schema_version INTEGER NOT NULL DEFAULT 1
        CHECK(schema_version >= 1),

    content_json TEXT NOT NULL
        CHECK(json_valid(content_json)),

    classification_snapshot_json TEXT NOT NULL
        CHECK(json_valid(classification_snapshot_json)),

    content_hash TEXT NOT NULL
        CHECK(
            length(content_hash) = 64
            AND content_hash NOT GLOB '*[^0-9a-f]*'
        ),

    revision_note TEXT,

    restored_from_version_no INTEGER,

    created_at INTEGER NOT NULL,

    CHECK(
        restored_from_version_no IS NULL
        OR (
            restored_from_version_no >= 1
            AND restored_from_version_no < version_no
        )
    ),

    CHECK(
        json_type(content_json, '$')
        IS 'object'
    ),

    CHECK(
        json_type(content_json, '$.root')
        IS 'object'
    ),

    CHECK(
        json_type(content_json, '$.subQuestions')
        IS 'array'
    ),

    CHECK(
        json_type(content_json, '$.schemaVersion')
        IS 'integer'
        AND json_extract(
            content_json,
            '$.schemaVersion'
        ) = schema_version
    ),

    CHECK(
        json_type(content_json, '$.root.scoreUnits')
        IS 'integer'
        AND json_extract(
            content_json,
            '$.root.scoreUnits'
        ) = score_units
    ),

    CHECK(
        json_type(
            classification_snapshot_json,
            '$'
        ) IS 'object'
    ),

    UNIQUE(question_id, version_no),

    UNIQUE(subject_id, id),

    FOREIGN KEY(question_id)
        REFERENCES questions(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, primary_chapter_id)
        REFERENCES chapters(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(answer_type_id)
        REFERENCES answer_types(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, question_type_id)
        REFERENCES question_types(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(difficulty_id)
        REFERENCES difficulty_levels(id)
        ON DELETE RESTRICT
) STRICT;


CREATE INDEX idx_question_versions_chapter
ON question_versions(
    primary_chapter_id,
    question_id,
    version_no
);


CREATE INDEX idx_question_versions_subject
ON question_versions(
    subject_id,
    created_at DESC
);


CREATE INDEX idx_question_versions_type
ON question_versions(question_type_id);


CREATE INDEX idx_question_versions_answer_type
ON question_versions(answer_type_id);


CREATE INDEX idx_question_versions_difficulty
ON question_versions(difficulty_id);


CREATE INDEX idx_question_versions_hash
ON question_versions(content_hash);


-- 正式版本主记录禁止直接修改

CREATE TRIGGER trg_question_versions_immutable
BEFORE UPDATE ON question_versions
BEGIN
    SELECT RAISE(
        ABORT,
        'question_version_is_immutable'
    );
END;


-- ============================================================
-- C03 题目关联章节
-- ============================================================

CREATE TABLE question_version_chapters (
    version_id TEXT NOT NULL,

    chapter_id TEXT NOT NULL,

    subject_id TEXT NOT NULL,

    PRIMARY KEY(version_id, chapter_id),

    FOREIGN KEY(subject_id, version_id)
        REFERENCES question_versions(subject_id, id)
        ON DELETE CASCADE,

    FOREIGN KEY(subject_id, chapter_id)
        REFERENCES chapters(subject_id, id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_chapters_reverse
ON question_version_chapters(
    chapter_id,
    version_id
);


-- 关联章节不能重复包含主章节

CREATE TRIGGER trg_question_chapters_no_primary_insert
BEFORE INSERT ON question_version_chapters
WHEN EXISTS (
    SELECT 1
    FROM question_versions
    WHERE id = NEW.version_id
      AND primary_chapter_id = NEW.chapter_id
)
BEGIN
    SELECT RAISE(
        ABORT,
        'primary_chapter_duplicated'
    );
END;


CREATE TRIGGER trg_question_chapters_no_primary_update
BEFORE UPDATE ON question_version_chapters
WHEN EXISTS (
    SELECT 1
    FROM question_versions
    WHERE id = NEW.version_id
      AND primary_chapter_id = NEW.chapter_id
)
BEGIN
    SELECT RAISE(
        ABORT,
        'primary_chapter_duplicated'
    );
END;


-- ============================================================
-- C04 题目知识点关联
-- ============================================================

CREATE TABLE question_version_knowledge_points (
    version_id TEXT NOT NULL,

    knowledge_point_id TEXT NOT NULL,

    subject_id TEXT NOT NULL,

    PRIMARY KEY(
        version_id,
        knowledge_point_id
    ),

    FOREIGN KEY(subject_id, version_id)
        REFERENCES question_versions(subject_id, id)
        ON DELETE CASCADE,

    FOREIGN KEY(subject_id, knowledge_point_id)
        REFERENCES knowledge_points(subject_id, id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_knowledge_reverse
ON question_version_knowledge_points(
    knowledge_point_id,
    version_id
);


-- ============================================================
-- C05 题目内容特征关联
-- ============================================================

CREATE TABLE question_version_features (
    version_id TEXT NOT NULL,

    feature_id TEXT NOT NULL,

    PRIMARY KEY(version_id, feature_id),

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE,

    FOREIGN KEY(feature_id)
        REFERENCES content_features(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_features_reverse
ON question_version_features(
    feature_id,
    version_id
);


-- ============================================================
-- C06 题目标签关联
-- ============================================================

CREATE TABLE question_version_tags (
    version_id TEXT NOT NULL,

    tag_id TEXT NOT NULL,

    PRIMARY KEY(version_id, tag_id),

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE,

    FOREIGN KEY(tag_id)
        REFERENCES tags(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_tags_reverse
ON question_version_tags(
    tag_id,
    version_id
);


-- ============================================================
-- C07 题目来源关联
-- ============================================================

CREATE TABLE question_version_sources (
    version_id TEXT NOT NULL,

    source_id TEXT NOT NULL,

    original_question_no TEXT,

    page_reference TEXT,

    is_primary INTEGER NOT NULL DEFAULT 0
        CHECK(is_primary IN (0, 1)),

    notes TEXT,

    PRIMARY KEY(version_id, source_id),

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE,

    FOREIGN KEY(source_id)
        REFERENCES sources(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE UNIQUE INDEX uq_question_version_primary_source
ON question_version_sources(version_id)
WHERE is_primary = 1;


CREATE INDEX idx_question_version_sources_reverse
ON question_version_sources(
    source_id,
    version_id
);


-- ============================================================
-- C08 题目个人属性
-- ============================================================

CREATE TABLE question_user_states (
    question_id TEXT PRIMARY KEY,

    is_favorite INTEGER NOT NULL DEFAULT 0
        CHECK(is_favorite IN (0, 1)),

    is_important INTEGER NOT NULL DEFAULT 0
        CHECK(is_important IN (0, 1)),

    personal_note TEXT,

    updated_at INTEGER NOT NULL,

    FOREIGN KEY(question_id)
        REFERENCES questions(id)
        ON DELETE CASCADE
) STRICT;


CREATE INDEX idx_question_states_favorites
ON question_user_states(question_id)
WHERE is_favorite = 1;


CREATE INDEX idx_question_states_important
ON question_user_states(question_id)
WHERE is_important = 1;


-- ============================================================
-- C09 题目版本锁定控制
-- ============================================================

CREATE TABLE question_version_controls (
    version_id TEXT PRIMARY KEY,

    is_locked INTEGER NOT NULL DEFAULT 0
        CHECK(is_locked IN (0, 1)),

    lock_note TEXT,

    updated_at INTEGER NOT NULL,

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE
) STRICT;


-- 删除版本前检查锁定状态

CREATE TRIGGER trg_question_versions_protect_locked
BEFORE DELETE ON question_versions
WHEN EXISTS (
    SELECT 1
    FROM question_version_controls
    WHERE version_id = OLD.id
      AND is_locked = 1
)
BEGIN
    SELECT RAISE(
        ABORT,
        'question_version_is_locked'
    );
END;


-- ============================================================
-- CV01 当前题目视图
-- ============================================================

CREATE VIEW current_questions AS
SELECT
    q.id AS question_id,
    q.question_no,
    q.current_version_no,

    v.id AS version_id,
    v.subject_id,
    v.primary_chapter_id,
    v.answer_type_id,
    v.question_type_id,
    v.difficulty_id,

    v.score_units,
    v.schema_version,
    v.content_json,
    v.classification_snapshot_json,
    v.content_hash,
    v.revision_note,

    q.created_at,
    q.updated_at,

    COALESCE(us.is_favorite, 0) AS is_favorite,
    COALESCE(us.is_important, 0) AS is_important,

    us.personal_note

FROM questions AS q

JOIN question_versions AS v
    ON v.question_id = q.id
   AND v.version_no = q.current_version_no

LEFT JOIN question_user_states AS us
    ON us.question_id = q.id

WHERE q.deleted_at IS NULL;
15.1 本次SQL的关键设计
延迟外键检查
题目身份表指向正式版本，正式版本又指向题目身份。
<TEXT>questions
    │
    └── current_version_no
              │
              ↓
       question_versions
              │
              └── question_id
                       │
                       └── questions
这里采用：
<SQL>DEFERRABLE INITIALLY DEFERRED
允许在同一事务中先建立题目身份，再写入首个正式版本。
事务提交时，如果当前版本不存在，数据库将拒绝提交。
因此，新题目的建立必须在一个完整事务中执行。
历史版本内容保护
触发器：
<TEXT>trg_question_versions_immutable
用于防止直接修改正式版本主记录。
当前题目视图
通过：
<SQL>SELECT * FROM current_questions;
可以直接查询全部未进入回收站的题目当前版本。
后续题库列表页面优先从该逻辑入口读取题目。

十六、建立数据库自动初始化程序
现在开始建立可以实际运行的数据库初始化工具。
创建文件：
<TEXT>D:\EduQuestionBank\scripts\init-db.mjs
文件内容如下。
<JAVASCRIPT>import { DatabaseSync } from "node:sqlite"

import {
  mkdirSync,
  readFileSync,
  readdirSync
} from "node:fs"

import {
  dirname,
  join
} from "node:path"

import { fileURLToPath } from "node:url"
import { createHash } from "node:crypto"

const currentFile = fileURLToPath(import.meta.url)

const projectRoot = dirname(dirname(currentFile))

const databaseDir = join(
  projectRoot,
  "dev-data",
  "database"
)

const migrationsDir = join(
  projectRoot,
  "database",
  "migrations"
)

const databasePath = join(
  databaseDir,
  "edu-question-bank.sqlite"
)

mkdirSync(databaseDir, {
  recursive: true
})

console.log("")
console.log("========================================")
console.log("EduQuestionBank Database Initialization")
console.log("========================================")
console.log("")

console.log("Database:", databasePath)

const db = new DatabaseSync(databasePath)

try {
  db.exec(`
    PRAGMA foreign_keys = ON;
    PRAGMA busy_timeout = 5000;
    PRAGMA journal_mode = WAL;
    PRAGMA synchronous = FULL;
  `)

  const foreignKeys = db.prepare(
    "PRAGMA foreign_keys"
  ).get()

  if (foreignKeys.foreign_keys !== 1) {
    throw new Error(
      "SQLite foreign keys are disabled"
    )
  }

  const version = db.prepare(
    "SELECT sqlite_version() AS version"
  ).get()

  console.log("SQLite version:", version.version)

  const jsonSupport = db.prepare(
    "SELECT json_valid('{}') AS supported"
  ).get()

  if (jsonSupport.supported !== 1) {
    throw new Error(
      "SQLite JSON functions are unavailable"
    )
  }

  db.exec(`
    CREATE TABLE IF NOT EXISTS schema_migrations (
      version INTEGER PRIMARY KEY,

      file_name TEXT NOT NULL UNIQUE,

      checksum TEXT NOT NULL,

      applied_at INTEGER NOT NULL
    ) STRICT;
  `)

  const migrationFiles = readdirSync(
    migrationsDir
  )
    .filter(
      file => /^\d{4}_[a-z0-9_]+\.sql$/.test(file)
    )
    .sort()

  if (migrationFiles.length === 0) {
    throw new Error(
      "No migration files found"
    )
  }

  let expectedVersion = 1

  for (const file of migrationFiles) {
    const migrationVersion = Number(
      file.slice(0, 4)
    )

    if (migrationVersion !== expectedVersion) {
      throw new Error(
        `Unexpected migration order: ${file}`
      )
    }

    expectedVersion += 1

    const fullPath = join(
      migrationsDir,
      file
    )

    const sql = readFileSync(
      fullPath,
      "utf8"
    )
      .replace(/^\uFEFF/, "")
      .replace(/\r\n/g, "\n")

    if (!sql.trim()) {
      throw new Error(
        `Empty migration: ${file}`
      )
    }

    const checksum = createHash("sha256")
      .update(sql)
      .digest("hex")

    const existing = db.prepare(`
      SELECT
        version,
        file_name,
        checksum

      FROM schema_migrations

      WHERE version = ?
    `).get(migrationVersion)

    if (existing) {
      if (
        existing.file_name !== file ||
        existing.checksum !== checksum
      ) {
        throw new Error(
          `Applied migration changed: ${file}`
        )
      }

      console.log("[SKIP]", file)

      continue
    }

    console.log("[APPLY]", file)

    db.exec("BEGIN IMMEDIATE")

    try {
      db.exec(sql)

      const errors = db.prepare(
        "PRAGMA foreign_key_check"
      ).all()

      if (errors.length > 0) {
        throw new Error(
          `Foreign key errors: ${
            JSON.stringify(errors)
          }`
        )
      }

      db.prepare(`
        INSERT INTO schema_migrations (
          version,
          file_name,
          checksum,
          applied_at
        )
        VALUES (?, ?, ?, ?)
      `).run(
        migrationVersion,
        file,
        checksum,
        Date.now()
      )

      db.exec("COMMIT")

      console.log("[SUCCESS]", file)

    } catch (error) {
      db.exec("ROLLBACK")

      throw error
    }
  }

  const integrity = db.prepare(
    "PRAGMA integrity_check"
  ).get()

  if (integrity.integrity_check !== "ok") {
    throw new Error(
      "Database integrity check failed"
    )
  }

  const tableCount = db.prepare(`
    SELECT COUNT(*) AS total

    FROM sqlite_schema

    WHERE type = 'table'

      AND name NOT LIKE 'sqlite_%'
  `).get()

  const viewCount = db.prepare(`
    SELECT COUNT(*) AS total

    FROM sqlite_schema

    WHERE type = 'view'
  `).get()

  const triggerCount = db.prepare(`
    SELECT COUNT(*) AS total

    FROM sqlite_schema

    WHERE type = 'trigger'
  `).get()

  console.log("")
  console.log("Tables:", tableCount.total)
  console.log("Views:", viewCount.total)
  console.log("Triggers:", triggerCount.total)
  console.log("Integrity: OK")

  console.log("")
  console.log("Database initialization completed.")
  console.log("")

} catch (error) {
  console.error("")
  console.error("Database initialization failed.")
  console.error(error)

  process.exitCode = 1

} finally {
  db.close()
}
16.1 该初始化程序提供的能力

































































功能当前支持自动创建数据库目录✅自动创建SQLite数据库✅自动启用外键✅自动启用WAL✅自动执行建表脚本✅按顺序执行数据库迁移✅已执行迁移跳过✅已应用脚本变更检测✅单次迁移失败回滚✅数据库完整性检查✅外键一致性检查✅数据表数量统计✅升级前正式备份后续专项迁移恢复中心后续专项
这是一套开发阶段数据库初始化原型。
正式产品的数据库升级前恢复点、磁盘空间检查、迁移失败恢复等功能将在EQB-005-I完善。

十七、第一次实际创建数据库
目前你应该已经建立以下文件。
<TEXT>D:\EduQuestionBank
│
├── package.json
├── .gitignore
│
├── database
│   └── migrations
│       ├── 0001_education_foundation.sql
│       └── 0002_question_core.sql
│
└── scripts
    └── init-db.mjs
在VS Code中打开终端。
或者打开PowerShell，执行：
<POWERSHELL>cd D:\EduQuestionBank
然后执行：
<POWERSHELL>npm run db:init
如果PowerShell限制运行npm脚本，可以使用：
<POWERSHELL>npm.cmd run db:init
正常情况下预期输出如下。
<TEXT>========================================
EduQuestionBank Database Initialization
========================================

Database:
D:\EduQuestionBank\dev-data\database\edu-question-bank.sqlite

SQLite version: x.xx.x

[APPLY] 0001_education_foundation.sql
[SUCCESS] 0001_education_foundation.sql

[APPLY] 0002_question_core.sql
[SUCCESS] 0002_question_core.sql

Tables: 28
Views: 1
Triggers: 8
Integrity: OK

Database initialization completed.
以上是根据本轮SQL结构推导的预期结果，尚未在你的本地环境实际执行。
成功后会生成：
<TEXT>D:\EduQuestionBank\dev-data\database\edu-question-bank.sqlite
数据表数量构成：

























数据表来源数量EQB-005-B基础教育数据18EQB-005-C核心题目数据9数据库迁移记录表1合计28
再次执行：
<POWERSHELL>npm run db:init
预期会显示：
<TEXT>[SKIP] 0001_education_foundation.sql
[SKIP] 0002_question_core.sql
这意味着迁移记录能够识别已经完成的建表操作。

十八、建立第一道数学测试题
接下来建立一份独立测试程序，用来验证题目正式保存、历史版本、回收站以及数学内容结构。
创建文件：
<TEXT>D:\EduQuestionBank\scripts\test-question.mjs
以下脚本使用开发数据库，并在一个事务内创建测试数据。测试结束后默认回滚，避免反复运行时污染题库。
如果希望在数据库中实际保留这道示例题，也提供了单独的保留参数。
<JAVASCRIPT>import { DatabaseSync } from "node:sqlite"

import {
  randomUUID,
  createHash
} from "node:crypto"

import { fileURLToPath } from "node:url"
import { existsSync } from "node:fs"
import assert from "node:assert/strict"

const databasePath = fileURLToPath(
  new URL(
    "../dev-data/database/edu-question-bank.sqlite",
    import.meta.url
  )
)

if (!existsSync(databasePath)) {
  throw new Error(
    "Database not found. Run npm run db:init first."
  )
}

const keepData = process.argv.includes("--keep")

const db = new DatabaseSync(databasePath)

db.exec(`
  PRAGMA foreign_keys = ON;
  PRAGMA busy_timeout = 5000;
`)

const now = Date.now()

function run(sql, ...params) {
  return db.prepare(sql).run(...params)
}

function get(sql, ...params) {
  return db.prepare(sql).get(...params)
}

function addBase(table, code, name, extra = {}) {
  const row = {
    id: randomUUID(),
    code,
    name,
    created_at: now,
    updated_at: now,
    ...extra
  }

  const keys = Object.keys(row)

  const placeholders = keys
    .map(() => "?")
    .join(",")

  run(
    `INSERT INTO ${table}
     (${keys.join(",")})
     VALUES (${placeholders})`,
    ...Object.values(row)
  )

  return row.id
}

function math(latex) {
  return {
    type: "mathBlock",
    latex
  }
}

function paragraph(text) {
  return {
    type: "paragraph",
    content: [
      {
        type: "text",
        text
      }
    ]
  }
}

try {
  db.exec("BEGIN IMMEDIATE")

  const suffix = randomUUID()
    .slice(0, 8)
    .toUpperCase()

  const stageId = addBase(
    "education_stages",
    `TEST_JUNIOR_${suffix}`,
    "初中（测试）"
  )

  const subjectId = addBase(
    "subjects",
    `TEST_MATH_${suffix}`,
    "数学（测试）"
  )

  run(`
    INSERT INTO stage_subjects (
      stage_id,
      subject_id,
      created_at,
      updated_at
    )
    VALUES (?, ?, ?, ?)
  `, stageId, subjectId, now, now)

  const gradeId = addBase(
    "grades",
    "G09",
    "九年级",
    {
      stage_id: stageId
    }
  )

  const editionId = addBase(
    "textbook_editions",
    `TEST_EDITION_${suffix}`,
    "示例教材版本"
  )

  const volumeId = addBase(
    "textbook_volumes",
    `TEST_VOLUME_${suffix}`,
    "上册（测试）"
  )

  const textbookId = addBase(
    "textbooks",
    `TEST_BOOK_${suffix}`,
    "九年级数学上册（测试）",
    {
      stage_id: stageId,
      subject_id: subjectId,
      grade_id: gradeId,
      edition_id: editionId,
      volume_id: volumeId
    }
  )

  const chapterId = addBase(
    "chapters",
    "CH22",
    "二次函数",
    {
      subject_id: subjectId,
      textbook_id: textbookId
    }
  )

  const pointId = addBase(
    "knowledge_points",
    "QUADRATIC_FUNCTION",
    "二次函数的图象和性质",
    {
      subject_id: subjectId
    }
  )

  function getAnswerType(code, name) {
    const existing = get(`
      SELECT id
      FROM answer_types
      WHERE code = ?
    `, code)

    if (existing) {
      return existing.id
    }

    return addBase(
      "answer_types",
      code,
      name
    )
  }

  const answerTypeId = getAnswerType(
    "COMPOSITE",
    "组合题"
  )

  getAnswerType(
    "WRITTEN",
    "主观作答"
  )

  const questionId = randomUUID()

  const questionNo = `TEST-${suffix}`

  const document = {
    schemaVersion: 1,

    root: {
      id: "root",

      answerType: "COMPOSITE",

      scoreUnits: 1000,

      stem: [
        paragraph("已知二次函数："),
        math("y=x^2-4x+3")
      ],

      options: [],
      blanks: [],
      answers: [],
      solutions: []
    },

    subQuestions: [
      {
        id: "sub-1",

        answerType: "WRITTEN",

        scoreUnits: 400,

        stem: [
          paragraph("求该函数图象的顶点坐标。")
        ],

        options: [],
        blanks: [],

        answers: [
          {
            id: "answer-1",
            kind: "written",
            content: [
              math("(2,-1)")
            ]
          }
        ],

        solutions: [
          {
            id: "solution-1",
            title: "配方法",

            steps: [
              math("y=(x-2)^2-1"),
              paragraph("所以顶点坐标为："),
              math("(2,-1)")
            ]
          }
        ]
      },

      {
        id: "sub-2",

        answerType: "WRITTEN",

        scoreUnits: 600,

        stem: [
          paragraph("求该函数图象与x轴的交点坐标。")
        ],

        options: [],
        blanks: [],

        answers: [
          {
            id: "answer-2",

            kind: "written",

            content: [
              math("(1,0),\\quad(3,0)")
            ]
          }
        ],

        solutions: [
          {
            id: "solution-2",

            title: "因式分解法",

            steps: [
              math("x^2-4x+3=0"),
              math("(x-1)(x-3)=0"),
              math("x_1=1,\\quad x_2=3")
            ]
          }
        ]
      }
    ]
  }

  const totalScore = document.subQuestions
    .reduce(
      (sum, item) => sum + item.scoreUnits,
      0
    )

  assert.equal(
    totalScore,
    document.root.scoreUnits
  )

  run(`
    INSERT INTO questions (
      id,
      question_no,
      current_version_no,
      created_at,
      updated_at
    )
    VALUES (?, ?, 1, ?, ?)
  `, questionId, questionNo, now, now)

  function saveVersion(
    versionNo,
    content,
    note,
    restoredFrom = null
  ) {
    const versionId = randomUUID()

    const contentJson = JSON.stringify(content)

    const hash = createHash("sha256")
      .update(contentJson)
      .digest("hex")

    const snapshot = JSON.stringify({
      subject: {
        id: subjectId,
        name: "数学（测试）"
      },

      primaryChapter: {
        id: chapterId,
        name: "二次函数"
      },

      knowledgePoints: [
        {
          id: pointId,
          name: "二次函数的图象和性质"
        }
      ]
    })

    run(`
      INSERT INTO question_versions (
        id,
        question_id,
        version_no,
        subject_id,
        primary_chapter_id,
        answer_type_id,
        score_units,
        schema_version,
        content_json,
        classification_snapshot_json,
        content_hash,
        revision_note,
        restored_from_version_no,
        created_at
      )
      VALUES (
        ?, ?, ?, ?, ?, ?, ?,
        ?, ?, ?, ?, ?, ?, ?
      )
    `,
      versionId,
      questionId,
      versionNo,
      subjectId,
      chapterId,
      answerTypeId,
      content.root.scoreUnits,
      content.schemaVersion,
      contentJson,
      snapshot,
      hash,
      note,
      restoredFrom,
      Date.now()
    )

    run(`
      INSERT INTO question_version_knowledge_points (
        version_id,
        knowledge_point_id,
        subject_id
      )
      VALUES (?, ?, ?)
    `, versionId, pointId, subjectId)

    run(`
      UPDATE questions

      SET current_version_no = ?,
          updated_at = ?

      WHERE id = ?
    `, versionNo, Date.now(), questionId)

    return versionId
  }

  const firstVersionId = saveVersion(
    1,
    document,
    "初始录入"
  )

  const documentV2 = structuredClone(document)

  documentV2.subQuestions[0].solutions.push({
    id: "solution-3",

    title: "顶点公式法",

    steps: [
      math("x=-\\frac{b}{2a}=2"),
      math("y=2^2-4\\times2+3=-1"),
      math("(2,-1)")
    ]
  })

  saveVersion(
    2,
    documentV2,
    "增加顶点公式法"
  )

  const original = get(`
    SELECT content_json

    FROM question_versions

    WHERE id = ?
  `, firstVersionId)

  saveVersion(
    3,
    JSON.parse(original.content_json),
    "从V1恢复",
    1
  )

  const versionCount = get(`
    SELECT COUNT(*) AS total

    FROM question_versions

    WHERE question_id = ?
  `, questionId)

  assert.equal(
    versionCount.total,
    3
  )

  const currentVersion = get(`
    SELECT *

    FROM current_questions

    WHERE question_id = ?
  `, questionId)

  assert.equal(
    currentVersion.current_version_no,
    3
  )

  assert.equal(
    currentVersion.score_units,
    1000
  )

  assert.equal(
    currentVersion.content_json,
    original.content_json
  )

  // 正式版本不可直接修改

  assert.throws(
    () => run(`
      UPDATE question_versions

      SET revision_note = '直接覆盖历史版本'

      WHERE id = ?
    `, firstVersionId),

    /question_version_is_immutable/
  )

  // 主章节不能作为关联章节重复加入

  assert.throws(
    () => run(`
      INSERT INTO question_version_chapters (
        version_id,
        chapter_id,
        subject_id
      )
      VALUES (?, ?, ?)
    `, firstVersionId, chapterId, subjectId),

    /primary_chapter_duplicated/
  )

  // 测试收藏

  run(`
    INSERT INTO question_user_states (
      question_id,
      is_favorite,
      updated_at
    )
    VALUES (?, 1, ?)
  `, questionId, Date.now())

  assert.equal(
    get(`
      SELECT is_favorite
      FROM current_questions
      WHERE question_id = ?
    `, questionId).is_favorite,

    1
  )

  // 进入回收站

  run(`
    UPDATE questions

    SET deleted_at = ?,
        deletion_reason = '回收站测试'

    WHERE id = ?
  `, Date.now(), questionId)

  assert.equal(
    get(`
      SELECT COUNT(*) AS total
      FROM current_questions
      WHERE question_id = ?
    `, questionId).total,

    0
  )

  // 恢复回收站题目

  run(`
    UPDATE questions

    SET deleted_at = NULL,
        deletion_reason = NULL,
        updated_at = ?

    WHERE id = ?
  `, Date.now(), questionId)

  assert.equal(
    get(`
      SELECT COUNT(*) AS total
      FROM current_questions
      WHERE question_id = ?
    `, questionId).total,

    1
  )

  // 锁定V1

  run(`
    INSERT INTO question_version_controls (
      version_id,
      is_locked,
      lock_note,
      updated_at
    )
    VALUES (?, 1, ?, ?)
  `,
    firstVersionId,
    "保留初始版本",
    Date.now()
  )

  assert.throws(
    () => run(`
      DELETE FROM question_versions
      WHERE id = ?
    `, firstVersionId),

    /question_version_is_locked/
  )

  const foreignKeyErrors = db.prepare(
    "PRAGMA foreign_key_check"
  ).all()

  assert.equal(
    foreignKeyErrors.length,
    0
  )

  assert.equal(
    get(
      "PRAGMA integrity_check"
    ).integrity_check,

    "ok"
  )

  if (keepData) {
    db.exec("COMMIT")
  } else {
    db.exec("ROLLBACK")
  }

  console.log("")
  console.log("====================================")
  console.log("EduQuestionBank Question Test")
  console.log("====================================")

  console.log("Question No:", questionNo)
  console.log("Question:", "二次函数综合题")
  console.log("Score:", "10分")
  console.log("SubQuestions:", 2)
  console.log("Versions:", 3)

  console.log("[PASS] Save question")
  console.log("[PASS] Multiple solutions")
  console.log("[PASS] Restore version")
  console.log("[PASS] Immutable version")
  console.log("[PASS] Chapter validation")
  console.log("[PASS] Favorite")
  console.log("[PASS] Recycle bin")
  console.log("[PASS] Locked version")
  console.log("[PASS] Foreign keys")
  console.log("[PASS] Integrity check")

  console.log(
    keepData
      ? "Demo data committed."
      : "Test data rolled back."
  )

  console.log("")

} catch (error) {
  try {
    db.exec("ROLLBACK")
  } catch {
    // 事务可能已结束
  }

  console.error(error)

  process.exitCode = 1

} finally {
  db.close()
}

十九、执行核心题目数据库测试
在PowerShell中执行：
<POWERSHELL>cd D:\EduQuestionBank
<POWERSHELL>npm run db:test
预期结果：
<TEXT>====================================
EduQuestionBank Question Test
====================================

Question No: TEST-XXXXXXXX
Question: 二次函数综合题
Score: 10分
SubQuestions: 2
Versions: 3

[PASS] Save question
[PASS] Multiple solutions
[PASS] Restore version
[PASS] Immutable version
[PASS] Chapter validation
[PASS] Favorite
[PASS] Recycle bin
[PASS] Locked version
[PASS] Foreign keys
[PASS] Integrity check

Test data rolled back.
默认情况下，测试完成后撤销测试事务，不留下测试数据。
19.1 实际保留第一道数学题
如果希望将刚才的数学示例题实际保留在开发题库中，执行：
<POWERSHELL>npm run db:test -- --keep
也可以直接执行：
<POWERSHELL>node scripts/test-question.mjs --keep
测试全部通过后，该题及相关示例基础数据才会提交到开发数据库。
每次带有 --keep 参数执行，都会创建一组新的测试数据。因此建议暂时只执行一次。
19.2 一键初始化及验证
后续也可以执行：
<POWERSHELL>npm run db:setup
该命令将依次完成：
<TEXT>数据库初始化
    ↓
检查待执行数据库迁移
    ↓
执行迁移
    ↓
数据库完整性检查
    ↓
核心题目测试
    ↓
回滚临时测试数据

二十、使用DB Browser查看实际题库
打开已经安装的：
<TEXT>DB Browser for SQLite
建议在上述脚本运行结束后操作。
选择：
<TEXT>打开数据库
打开：
<TEXT>D:\EduQuestionBank\dev-data\database\edu-question-bank.sqlite
20.1 预期数据库结构
<TEXT>edu-question-bank.sqlite
│
├── Tables
│   ├── education_stages
│   ├── subjects
│   ├── stage_subjects
│   ├── grades
│   ├── textbook_editions
│   ├── textbook_volumes
│   ├── textbooks
│   ├── chapters
│   ├── knowledge_points
│   ├── chapter_knowledge_points
│   ├── answer_types
│   ├── question_types
│   ├── content_features
│   ├── difficulty_levels
│   ├── tag_categories
│   ├── tags
│   ├── source_types
│   ├── sources
│   │
│   ├── questions
│   ├── question_versions
│   ├── question_version_chapters
│   ├── question_version_knowledge_points
│   ├── question_version_features
│   ├── question_version_tags
│   ├── question_version_sources
│   ├── question_user_states
│   ├── question_version_controls
│   │
│   └── schema_migrations
│
├── Views
│   └── current_questions
│
├── Indexes
│
└── Triggers
20.2 查看所有当前题目
切换至“执行SQL”页面。
执行：
<SQL>SELECT
    question_no AS 题目编号,

    current_version_no AS 当前版本,

    score_units / 100.0 AS 分值,

    is_favorite AS 是否收藏,

    is_important AS 是否重点

FROM current_questions;
如果已经使用 --keep 参数成功保留示例数据，可以看到类似结果。



















题目编号当前版本分值是否收藏是否重点TEST-XXXXXXXX310.010
20.3 查看历史版本
<SQL>SELECT
    q.question_no AS 题目编号,

    v.version_no AS 版本号,

    v.revision_note AS 版本说明,

    v.restored_from_version_no AS 恢复来源,

    COALESCE(
        c.is_locked,
        0
    ) AS 是否锁定

FROM question_versions AS v

JOIN questions AS q
    ON q.id = v.question_id

LEFT JOIN question_version_controls AS c
    ON c.version_id = v.id

ORDER BY
    q.question_no,
    v.version_no;
预期结果如下。

































题目编号版本号版本说明恢复来源是否锁定TEST-XXXXXXXX1初始录入NULL1TEST-XXXXXXXX2增加顶点公式法NULL0TEST-XXXXXXXX3从V1恢复10
20.4 查看数学题干
<SQL>SELECT
    question_no,

    json_extract(
        content_json,
        '$.root.stem[0].content[0].text'
    ) AS 题干文字,

    json_extract(
        content_json,
        '$.root.stem[1].latex'
    ) AS 数学公式,

    json_array_length(
        content_json,
        '$.subQuestions'
    ) AS 子题数量

FROM current_questions;
预期结果：















题干文字数学公式子题数量已知二次函数：y=x^2-4x+32
20.5 查看所有子题及独立分值
<SQL>SELECT
    q.question_no AS 题目编号,

    CAST(s.key AS INTEGER) + 1 AS 小题序号,

    json_extract(
        s.value,
        '$.stem[0].content[0].text'
    ) AS 子题题干,

    json_extract(
        s.value,
        '$.scoreUnits'
    ) / 100.0 AS 子题分值,

    json_array_length(
        s.value,
        '$.solutions'
    ) AS 解法数量

FROM current_questions AS q,

json_each(
    q.content_json,
    '$.subQuestions'
) AS s

ORDER BY
    q.question_no,
    CAST(s.key AS INTEGER);
预期结果：























小题序号子题题干子题分值解法数量1求该函数图象的顶点坐标。412求该函数图象与x轴的交点坐标。61
由于当前版本是从V1恢复生成的V3，因此第一小题恢复为初始的一种解法。V2仍然保留新增的第二种解法。

二十一、核心题目正式保存事务设计
本轮测试程序已经初步实现了题目正式保存过程。
后续正式应用需要将这些操作封装在统一的 QuestionService 中。
21.1 保存流程
#mermaid-1797384661037{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;fill:#333;}#mermaid-1797384661037 .error-icon{fill:#552222;}#mermaid-1797384661037 .error-text{fill:#552222;stroke:#552222;}#mermaid-1797384661037 .edge-thickness-normal{stroke-width:1px;}#mermaid-1797384661037 .edge-thickness-thick{stroke-width:3.5px;}#mermaid-1797384661037 .edge-pattern-solid{stroke-dasharray:0;}#mermaid-1797384661037 .edge-thickness-invisible{stroke-width:0;fill:none;}#mermaid-1797384661037 .edge-pattern-dashed{stroke-dasharray:3;}#mermaid-1797384661037 .edge-pattern-dotted{stroke-dasharray:2;}#mermaid-1797384661037 .marker{fill:#333333;stroke:#333333;}#mermaid-1797384661037 .marker.cross{stroke:#333333;}#mermaid-1797384661037 svg{font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:16px;}#mermaid-1797384661037 p{margin:0;}#mermaid-1797384661037 .label{font-family:"trebuchet ms",verdana,arial,sans-serif;color:#333;}#mermaid-1797384661037 .cluster-label text{fill:#333;}#mermaid-1797384661037 .cluster-label span{color:#333;}#mermaid-1797384661037 .cluster-label span p{background-color:transparent;}#mermaid-1797384661037 .label text,#mermaid-1797384661037 span{fill:#333;color:#333;}#mermaid-1797384661037 .node rect,#mermaid-1797384661037 .node circle,#mermaid-1797384661037 .node ellipse,#mermaid-1797384661037 .node polygon,#mermaid-1797384661037 .node path{fill:#ECECFF;stroke:#9370DB;stroke-width:1px;}#mermaid-1797384661037 .rough-node .label text,#mermaid-1797384661037 .node .label text,#mermaid-1797384661037 .image-shape .label,#mermaid-1797384661037 .icon-shape .label{text-anchor:middle;}#mermaid-1797384661037 .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#mermaid-1797384661037 .rough-node .label,#mermaid-1797384661037 .node .label,#mermaid-1797384661037 .image-shape .label,#mermaid-1797384661037 .icon-shape .label{text-align:center;}#mermaid-1797384661037 .node.clickable{cursor:pointer;}#mermaid-1797384661037 .root .anchor path{fill:#333333!important;stroke-width:0;stroke:#333333;}#mermaid-1797384661037 .arrowheadPath{fill:#333333;}#mermaid-1797384661037 .edgePath .path{stroke:#333333;stroke-width:2.0px;}#mermaid-1797384661037 .flowchart-link{stroke:#333333;fill:none;}#mermaid-1797384661037 .edgeLabel{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384661037 .edgeLabel p{background-color:rgba(232,232,232, 0.8);}#mermaid-1797384661037 .edgeLabel rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384661037 .labelBkg{background-color:rgba(232, 232, 232, 0.5);}#mermaid-1797384661037 .cluster rect{fill:#ffffde;stroke:#aaaa33;stroke-width:1px;}#mermaid-1797384661037 .cluster text{fill:#333;}#mermaid-1797384661037 .cluster span{color:#333;}#mermaid-1797384661037 div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:"trebuchet ms",verdana,arial,sans-serif;font-size:12px;background:hsl(80, 100%, 96.2745098039%);border:1px solid #aaaa33;border-radius:2px;pointer-events:none;z-index:100;}#mermaid-1797384661037 .flowchartTitleText{text-anchor:middle;font-size:18px;fill:#333;}#mermaid-1797384661037 rect.text{fill:none;stroke-width:0;}#mermaid-1797384661037 .icon-shape,#mermaid-1797384661037 .image-shape{background-color:rgba(232,232,232, 0.8);text-align:center;}#mermaid-1797384661037 .icon-shape p,#mermaid-1797384661037 .image-shape p{background-color:rgba(232,232,232, 0.8);padding:2px;}#mermaid-1797384661037 .icon-shape rect,#mermaid-1797384661037 .image-shape rect{opacity:0.5;background-color:rgba(232,232,232, 0.8);fill:rgba(232,232,232, 0.8);}#mermaid-1797384661037 :root{--mermaid-font-family:"trebuchet ms",verdana,arial,sans-serif;}是否异常异常异常异常异常用户点击正式保存检查题目内容结构检查子题层级检查答案及选项检查子题分值检查章节及知识点检查并提交附件资源开始SQLite事务新建题目？建立题目身份读取并检查当前版本号创建正式版本写入章节及知识点关联写入标签、特征及来源建立不可变资源引用更新当前版本更新搜索索引或登记重建任务提交数据库事务正式保存完成事务回滚保留编辑草稿并报告异常
21.2 哪些操作需要生成新版本

































































































用户操作是否生成正式版本修改题干是修改数学公式是修改图片是调整选择题选项是修改正确答案是增加独立解法是修改子题是修改默认分值是修改难度等级是修改业务题型是修改知识点是修改标签是修改来源是恢复历史版本是收藏题目否标记重点否修改个人备注否锁定历史版本否移入回收站否从回收站恢复否自动保存草稿否内容没有变化时点击保存原则上否
这一规则建议作为后续应用服务层的实现基准。

二十二、50万道题目的容量设计考虑
目前的版本化JSON结构每个正式版本保存完整内容，可以有效降低历史恢复和试卷快照生成的复杂度。
但也要考虑数据库增长。
假设：

50万道题目。
每道题平均4个正式版本。
每个版本平均10KB结构化内容。
图片及原始附件独立存储。

仅题目结构化内容就可能接近：
$$
500000\times4\times10\text{ KB}
\approx20\text{ GB}
$$
还需要额外考虑分类快照、索引、数据库页空间及附件文件。

































项目示例容量估算当前版本内容约5GB全部正式版本内容，含当前版本约20GB分类关系、索引及其他元数据需要实测原始图片资源取决于实际题库可再生成缓存可独立控制备份仓库取决于增量复用及保留策略
以上仅为容量估算，不是实际性能测试结果。
因此后续EQB-005-H需要重点验证：

50万当前题目的分页响应。
200万正式版本规模下的查询性能。
多条件筛选。
历史版本读取。
大型题库的数据库备份。
当前版本全文索引独立化。
版本内容去重及压缩方案的必要性。
SQL查询是否需要额外的当前分类投影表。

本轮不直接对题目JSON进行二进制压缩，方便先验证数据库内容、结构和查询方式。

二十三、当前实现边界及后续补强项
为了避免将开发原型误认为完整生产数据库，需要记录以下事项。






































































编号当前状态后续工作C-P01已支持JSON基础结构检查补充完整TypeScript文档校验C-P02已设计一级子题应用层强制禁止子题嵌套C-P03已支持多答案及多解法完善不同作答类型答案规则C-P04已保护正式版本主记录补充正式关联数据封存机制C-P05已支持历史恢复原型补充完整分类及资源恢复C-P06已支持SHA-256摘要增加规范化内容摘要及相似题检测C-P07已支持锁定版本检查补充历史版本清理服务C-P08已支持回收站补充永久删除及引用检查C-P09已建立版本查询视图完成50万题性能验证C-P10已建立迁移执行原型补充正式升级前恢复点C-P11尚未建立附件资源表EQB-005-D继续设计C-P12尚未建立正式初始化数据包后续建立学段、学科及数学题型种子数据
特别是正式题目内容校验，后续需要确保：

组合题必须存在独立子题。
子题内部不得再包含子题。
单选答案必须指向唯一有效选项。
多选答案必须指向合法选项。
填空答案必须对应实际填空位置。
正式版本作答类型与文档作答类型一致。
子题总分与主题目分值一致。
资源引用必须存在。
题目恢复必须完整复制当时的分类关联。
保存时检查是否发生并发版本变化。

以上规则将由数据库约束与应用服务共同落实。