# 参与 Project-Petrichor 开发

请在问题或提交说明里注明受影响的版本、Windows Build、架构、测试环境、复现步骤和预期行为。用合成数据或专用开发账号复现，勿上传密码、授权码、令牌、私钥和真实用户资料。

客户端改动需核对既有 Package Identity、Publisher、PhoneProductId、Client ID、回调协议与数据路径。升级测试要注明原安装版本和设备，暂未验证的环境请明确列出。修改第三方组件或素材时，保留其原始声明并记录再分发条件。

协议文档和兼容性入口见 [MobileCore 开发者参考](https://github.com/WPBase-MobileCore/MobileCore-Docs-Public)。

## 开发与持续集成

- 默认分支为 `main`，UWP 工程为 `src/Petrichor.App/Petrichor.App.csproj`。
- 本仓库 CI 纳入 ARM、x86、x64，最低系统版本为 `10.0.15063.0`。
- 本地测试或编译检查：`dotnet run --project tests/Petrichor.Core.Tests/Petrichor.Core.Tests.csproj -c Release`。
- CI 运行离线 Core 测试，并对 ARM、x86、x64 的 Release 未签名包校验架构和最低系统版本。
- CI 只构建和上传未签名包；正式签名与发布仍由维护者在本地受控环境完成。

请从默认分支创建独立分支，并在 PR 中列出实际执行的验证、架构和未验证环境。CI 失败时先判断是工作流配置、工具链、网络依赖还是业务缺陷；不要为了“修绿”而跳过测试或修改业务行为。

提交前请运行相关测试、检查 `git diff`、确认没有凭据或真实用户数据，并同步更新 [CHANGELOG](CHANGELOG.md) 的 Unreleased 与必要的 README/验证记录。

## 行为准则

请保持讨论聚焦技术事实，尊重不同设备和验证条件。漏洞和敏感信息按 [SECURITY](SECURITY.md) 私下报告。
