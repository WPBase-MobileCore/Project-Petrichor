# Project-Petrichor 仓库协作说明

## 范围与约束

- 本仓库是 UWP 客户端。治理改动应限于 CI、文档、模板和开发配置；不要顺手修改业务代码、包身份、Publisher、PhoneProductId、最低系统版本或 LICENSE。
- 不要提交密码、令牌、Cookie、PFX/P12/PVK 私钥、真实用户数据或设备诊断中的敏感信息。
- 共享 CI 固定到组织 `.github` 仓库的已审核提交，不使用浮动分支作为可调用工作流。

## 构建与验证

- 默认分支：`main`。
- UWP 工程：`src/Petrichor.App/Petrichor.App.csproj`。
- 纳入 CI 的架构：ARM、x86、x64。
- 清单最低系统版本：`10.0.15063.0`。
- 本地测试或编译检查：`dotnet run --project tests/Petrichor.Core.Tests/Petrichor.Core.Tests.csproj -c Release`。
- CI 运行离线 Core 测试，并对 ARM、x86、x64 的 Release 未签名包校验架构和最低系统版本。
- Hosted runner 的较新 UAP SDK 已提供 Windows 元数据引用；`scripts/Build-CI.ps1` 用临时工程覆盖层移除历史重复 `Reference`，避免 XAML 编译器重复类型，源码工程不变。

Windows 构建需要带 UWP 工作负载的 MSBuild、对应 Windows SDK 和 PowerShell。不要在没有真机证据时把桌面调试结果写成手机验收结论。

## 提交与 PR

- 从默认分支创建独立分支，一个 PR 只处理一个可审查目标。
- 提交说明使用 `docs:`、`ci:`、`chore:` 等前缀；涉及用户可见变化时同步更新 CHANGELOG 的 Unreleased。
- PR 中列出实际运行的命令、架构、结果和未验证环境；基础设施错误与业务缺陷分开记录。
- 更改 Package Identity、Publisher、回调协议、证书或数据路径时，必须在 PR 中明确说明兼容性和升级影响。
