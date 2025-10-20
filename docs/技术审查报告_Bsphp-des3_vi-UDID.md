Bsphp-des3_vi-UDID 仓库中文技术审查报告

版本: 2025-10-20

一、项目结构与主要模块说明
- 顶层结构
  - myipad.cn.xcodeproj: Xcode 项目，目标产物为动态库 myipad.cn.dylib（iOS/Objective‑C）。
  - Bsphp/: 客户端核心源码与第三方库（Objective‑C/ObjC++）。
    - AFNetworking/: 网络库（AFNetworking 源码内置）。
    - MBProgressHUD/: HUD 库源码内置。
    - bsphp/: 自有工具组件与加解密实现（3DES、Base64、URL 编解码、Keychain 等）。
    - WX_NongShiFu123.h/mm: 客户端核心逻辑，负责拉起验证流程、弹窗、心跳、试用、解绑、UDID/IDFV 读取、公告与版本弹窗等。
    - Config.h/m: 全局配置项与网络请求包装；包含服务端地址、密钥、加密参数、心跳周期等。
  - SCLAlertView/: 第三方弹窗库源码内置。
  - udid.php: 服务器端 PHP 脚本，用于生成/签名 mobileconfig 描述文件、回传 UDID、黑名单判断、以及与 BS 后端联动。
  - 1.mobileprovision: 用于引导 iOS 设置页（安装描述文件，非必需但提升体验）。
  - README.md: 使用说明（中文）。
  - 若干说明/演示图片与一个 zip 包。

- 运行时关键对象/文件
  - WX_NongShiFu123.mm: 核心控制器（通过 +load 与主线程调度触发验证流程）。
  - Config.h/m: 提供常量定义（BSPHP_HOST、密钥、版本号、加密 IV 等）与 NetTool 的网络封装。
  - bsphp/DES3Util.[hm]: 实现 3DES(CBC) + Base64，IV 来自 Config.h 的 gIv（仅 8 字节）。
  - bsphp/getKeychain.[hm]: 简单 Keychain 存取封装。
  - udid.php: 生成描述文件、可选签名（shell_exec openssl）、回写缓存文件、查询黑名单与 UDID 存在性，负责 APP URL 回跳。

二、运行/构建步骤核验与补充
A. iOS 客户端（动态库）
- 本地构建
  1) 使用 Xcode 14+ 打开 myipad.cn.xcodeproj。
  2) 目标产物为动态库 myipad.cn.dylib，设置 iOS Base SDK（建议 iOS 13+）。
  3) 如需真机/越狱环境加载，按实际注入/越狱工具链配置签名与部署流程（本项目并非标准 App 工程，入口依赖 +load）。
  4) 根据环境修改 Config.h：
     - BSPHP_HOST: 指向 BS 后端 AppEn.php 接口完整 URL（建议改用 HTTPS）。
     - BSPHP_MUTUALKEY/BSPHP_INSGIN/BSPHP_TOSGIN/BSPHP_PASSWORD: 与后端保持一致；避免将生产密钥提交到仓库。
     - gIv: 与服务端 3DES 约定的 8 字节 IV（强烈建议升级到 AES，见“改进建议”）。
     - UDID_HOST: 指向部署 udid.php 的站点目录（支持二级目录）。
     - BS_DSQ: 心跳周期（秒）。
  5) 将产出的动态库按业务需要注入到目标 App 进程（越狱/Hook 场景），或改造为静态库/源码集成（非 App Store 友好）。

- 运行时必需配置
  - iOS 端需具备 URL Schemes（用于 udid.php 回跳），由宿主 App 的 Info.plist 提供且与后端约定。
  - 若使用 UDID 模式：需可访问 UDID_HOST/udid.php，安装 mobileconfig 后可回跳。

B. 服务端 udid.php 部署
- 环境依赖
  - PHP 7.3+（带 openssl 扩展）。
  - BS 系统站点目录下必须存在 Plug/Plug.php（udid.php 会 include($_SERVER['DOCUMENT_ROOT'].'/Plug/Plug.php')）。
  - 可选：openssl 可执行程序（用于签名 mobileconfig）。

- 部署步骤
  1) 将 udid.php 上传至站点根目录或二级目录（例如 /udid/）。
  2) 将 1.mobileprovision（未掉签的企业证书描述文件）放到与 udid.php 同目录，用于引导“设置”界面（可选）。
  3) 如需签名描述文件：将 SSL 私钥保存为 key.key，PEM 证书保存为 pem.pem，均放在同级目录；udid.php 中设置 $签名=1。
  4) 配置数据库表前缀 $数据库表前缀（默认 bsphp_），与 BS 安装时一致。
  5) 若开启签名，需在 PHP 配置中允许 shell_exec（宝塔：PHP 设置-禁用函数移除 shell_exec）。
  6) 客户端 Config.h 的 UDID_HOST 指向该目录，并保证回跳 URL Scheme 与宿主 App 配置一致。

- 生产注意事项
  - 为避免命令注入与目录污染：限制 id/openurl/daihao 等参数字符集与长度；mobileconfig/缓存文件应放置至专用目录并加权限控制；shell 调用使用 escapeshellarg。
  - 站点强制 HTTPS，申请正规证书；服务器开启 HSTS；限制跨域与目录索引。

三、依赖清单与潜在风险
- 第三方依赖（源码内置）
  - AFNetworking（推测 3.x）：
    - 风险/建议：本仓库将 AFNetworking 直接内置，版本未知。建议改为通过包管理（CocoaPods/SPM）引入并及时升级；开启 ATS+TLS；如继续内置需补充版本与许可证信息。
  - MBProgressHUD：内置源码，版本未知。建议注明版本与许可证，或通过包管理升级。
  - SCLAlertView：内置源码，版本未知。建议注明版本与许可证，或通过包管理升级。

- 自研与系统 API
  - 加解密：3DES + MD5
    - 风险：3DES 已不被推荐；MD5 不适合安全签名；gIv 为固定 IV（弱配置）。
    - 建议：迁移到 AES‑256‑GCM 或至少 AES‑CBC + HMAC‑SHA256；签名使用 HMAC‑SHA256；弃用 MD5。
  - 网络：默认 http://（BSPHP_HOST），AFSecurityPolicy 关闭证书校验（Pinning None）。
    - 风险：明文传输 + 无证书校验，易受中间人攻击。
    - 建议：强制 HTTPS，开启证书校验与域名校验，必要时配置证书 Pinning。
  - Keychain 封装（getKeychain.m）
    - 风险/缺陷：反序列化类传入 [getKeychain class]，与实际存入 NSString 不匹配，可能导致读取失败（返回 nil）。
    - 建议：unarchivedObjectOfClass 使用 [NSString class]（或支持集合类型的 allowedClasses），并增加失败处理与迁移逻辑。

- PHP 侧
  - shell_exec 调用 openssl、参数直接拼接 $id，缺少 escapeshellarg 及白名单过滤。
    - 风险：命令注入、任意文件覆盖/创建。
  - SQL 语句直接拼接外部输入（黑名单/UDID 查询）。
    - 风险：SQL 注入（LIKE 模式尤其需转义）。
  - 将 openurl/daihao/udid 等写入当前目录 txt/mobileconfig 文件。
    - 风险：目录遍历/信息泄露；清理逻辑基于 rm GET 参数，缺少白名单与鉴权。

四、关键代码路径与数据流概览
- 客户端入口
  - main.m: NSObject 分类 +load 中在主线程调用 [[WX_NongShiFu123 alloc] BSPHP]，作为逻辑入口。
  - WX_NongShiFu123.mm#BSPHP: 
    - 校验网络 -> getBSphpSeSsL -> getXinxi（拉取软件信息与配置）
    - 根据“验证udid还是idfv”选择 getUDID 或 getIDFV
    - 试用逻辑 shiyong（可选）
    - 弹出激活码输入框 YZTC -> yanzhengAndUseIt（login.ic）
    - 启动心跳 getXinTiao（timeout.ic），定时检查冻结/到期/下线/公告/版本

- 加密/签名/请求
  - Config.m: NetTool Post_AppendURL
    - 请求前：将 param 序列化为 key=value&... 字符串 -> 使用 BSPHP_PASSWORD 的 MD5 作为 3DES key 加密 -> URL 编码
    - 同时计算签名 sgin（以 BSPHP_INSGIN 拼接 KEY 后 MD5），放入参数
    - 响应：反向 3DES 解密；以服务端返回字段 data/date/unix/microtime/appsafecode 拼接，套用 BSPHP_TOSGIN 后 MD5 校验 sgin

- 设备标识
  - UDID 模式：
    - 非越狱：通过 udid.php -> mobileconfig 安装 -> 写入 udid{随机id}.txt -> 回跳 URLScheme -> 客户端轮询读取。
    - 越狱：直接调用 MGCopyAnswer("SerialNumber") 读取序列号。
  - IDFV 模式：使用 identifierForVendor UUID，并存入共享 Keychain 保持多开一致。

- 弹窗与 UI
  - 系统弹窗或 SCL 弹窗由“系统弹窗/SCL弹窗”配置驱动；公告、更新、购买等均统一通过该层完成。
  - 过直播/录屏：基于 SCLAlertView 的 UI 绘制规避系统录屏（策略有效性取决于具体平台行为）。

- 错误处理
  - 网络错误多使用 showText("警告", "网络连接失败", Exit:YES) 并 exit(0)。
  - 签名校验失败返回 "-1000"；登录失败数据直接作为文案提示。
  - 大量场景直接 exit(0) 退出进程，用户体验与可观测性较弱。

- 服务器端（udid.php）数据流
  - GET id/openurl/daihao 入口 -> 写入 id.txt；POST mobileconfig 回调解析 UDID -> 落地 udid{id}.txt -> 301 跳转回 App URLScheme 或提示成功。
  - 黑名单查询：根据 code 或回调 UDID 组合 SQL 查询，判断备注中是否包含“黑”。
  - 可选签名：将 {id}.mobileconfig 通过 openssl smime 签为 2{id}.mobileconfig。

五、测试与质量状况
- 单元测试/集成测试：未发现任何测试代码。
- Lint/格式化：无 clang‑format/clang‑tidy/SwiftLint 等配置；存在中文变量名、宏混用与较多注释/日志。
- CI/CD：仓库未包含 CI 配置（.github/workflows 等）。
- 可观测性：客户端仅 NSLog；无持久化日志与埋点；服务端也缺少访问/错误日志策略。

六、潜在问题与改进建议（可量化任务清单）
A. 安全基线（高优先级，建议 1–2 周内完成）
1) 全面启用 HTTPS
   - 任务：将 BSPHP_HOST 改为 https://，服务器配置 TLS；启用 AFSecurityPolicy 校验证书和域名，可选开启证书 Pinning。
   - 影响面：客户端与服务端。
2) 加密/签名算法升级
   - 任务：客户端与服务端同步将 3DES/MD5 升级为 AES‑256‑GCM（或 AES‑CBC + HMAC‑SHA256），废弃固定 IV；密钥从配置中心下发，避免硬编码。
   - 验收：端到端联调通过，旧协议灰度下线。
3) PHP 命令注入与 SQL 注入修复
   - 任务：
     - 对 id/openurl/daihao/code 进行严格白名单校验（仅字母数字，下划线，固定长度），并使用 escapeshellarg 包裹 shell 参数。
     - 所有 SQL 参数使用参数化/转义（Plug.php 若支持参数化查询应切换）。
     - 将缓存/临时文件写入专用目录，并加 .htaccess/Nginx 规则禁止直接访问；删除逻辑加鉴权并改为服务端任务清理。
   - 验收：安全扫描通过；手工构造恶意参数无法突破。
4) 凭据管理
   - 任务：从仓库移除生产 BSPHP_HOST、密钥等；通过构建时注入或环境文件提供；README 提供占位与示例。

B. 稳定性与可维护性（中优先级）
5) Keychain 读写修复
   - 任务：getKeychain.m 中将 unarchivedObjectOfClass:[getKeychain class] 改为 [NSString class]；补充空值回退与迁移逻辑。
6) 错误处理与用户体验
   - 任务：减少直接 exit(0) 的使用；为网络错误/签名失败提供重试、反馈与上报；心跳失败采用退避重试。
7) 日志与可观测性
   - 任务：引入可控日志等级（DEBUG/INFO/WARN/ERROR）；新增重要事件埋点与持久化；服务端开启访问与错误日志，脱敏存储。
8) 依赖管理与版本升级
   - 任务：为 AFNetworking、MBProgressHUD、SCLAlertView 标注版本与许可证；考虑用 CocoaPods/SPM 管理并升级到安全版本。

C. 工程化与质量（中/低优先级）
9) 引入基础 CI
   - 任务：最小 CI 流水线：
     - iOS：xcodebuild 编译 + clang‑tidy/clang‑format 检查；
     - PHP：静态分析（PHPStan/Psalm）、安全扫描（phan/larastan）；
     - 安全依赖检查（OSSIndex/Snyk 之类，如可接入）；
     - 规则：禁止将密钥与证书文件提交到仓库。
10) 补充测试
   - 任务：为加解密、签名校验、参数拼装、心跳状态机、试用/解绑分支编写最小化单元测试（可将公共逻辑剥离为纯函数，便于测试）。
11) 代码规范
   - 任务：
     - 增加 clang‑format 配置，统一风格；
     - 适度消除中文变量名与宏名，保留注释中文；
     - 拆分 WX_NongShiFu123.mm（>1000 行）为若干模块（网络、UI、设备标识、业务状态机）。

D. 产品与合规（低/中优先级）
12) 隐私合规
   - 任务：在 README/隐私策略中明确 UDID/IDFV 使用目的、存储周期与用户权利；在应用首次运行前展示授权与说明。
13) 兼容性
   - 任务：自查在 iOS 12–17 设备上的行为（mobileconfig 安装、回跳策略、SCL 弹窗在“录屏/直播”下表现）。

七、补充清单：代码位置与建议变更点
- 客户端
  - /Bsphp/Config.h: 改为 HTTPS；去除生产密钥；gIv 升级说明；BS_DSQ 合理默认值（例如 300–600）。
  - /Bsphp/Config.m: NetTool Post_AppendURL 网络层增加超时、重试策略；日志脱敏（不打印密文）；响应签名失败时返回结构化错误。
  - /Bsphp/bsphp/DES3Util.[hm]: 迁移到 AES；新增单元测试。
  - /Bsphp/bsphp/getKeychain.m: 修复反序列化类；增加错误处理。
  - /Bsphp/WX_NongShiFu123.mm: 
    - 拆分方法与文件，精简 UI 线程逻辑；
    - 将 exit(0) 改为 UI 级引导 + 延迟退出或返回上层；
    - 心跳/公告/版本更新加入防抖与退避；
    - 越狱分支与非越狱分支隔离，便于测试。
- 服务端（udid.php）
  - shell_exec 调用：使用 escapeshellarg($id) 并校验 $id 仅包含 [A-Za-z0-9_\-] 且长度限制（<= 32）。
  - SQL：所有外部输入经参数化/转义处理，避免 LIKE 注入。
  - 文件落地：改为写入 /var/tmp/udid/ 或项目 tmp 目录，按 id 分目录，Nginx 禁止直接访问；清理逻辑由计划任务（cron）处理，去除公共 rm 接口。
  - 强制 HTTPS 与 HSTS；若可能，将 mobileconfig 签名改为服务内置调用库（避免 shell）。

八、结论
- 仓库可在越狱/注入场景下完成与 BS 后端配合的授权验证、UDID 绑定、公告与版本提示等功能。当前主要风险集中在：
  - 加密与传输安全（3DES/MD5/http）；
  - PHP 命令/SQL 注入与目录写入；
  - 客户端 Keychain 读取实现缺陷；
  - 工程化与测试缺失。
- 建议先完成“安全基线”的 4 项改造，并并行推进“稳定性与可维护性”的 4–8 项，随后补充 CI/测试与规范化。上述任务可在 2–4 周内以迭代方式完成，明显提升安全性与可维护性。
