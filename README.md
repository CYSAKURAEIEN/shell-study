# Shell 脚本学习项目

一个系统化的Shell脚本学习项目，从基础到进阶，包含丰富的示例代码和实践练习。

## 📚 项目简介

本项目旨在帮助初学者系统学习Shell脚本编程，内容涵盖从基础语法到高级技巧，适合：
- Shell脚本初学者
- 需要系统复习Shell知识的开发者
- 希望提升自动化脚本能力的运维人员

## 📂 项目结构

```
shell-study/
├── 01-basics/              # 基础示例
│   ├── variables.sh        # 变量使用
│   ├── conditions.sh       # 条件判断
│   ├── loops.sh           # 循环语句
│   ├── strings.sh         # 字符串操作
│   └── parameters.sh      # 参数处理
├── 02-advanced/           # 进阶示例
│   ├── functions.sh       # 函数定义与使用
│   ├── arrays.sh          # 数组操作
│   ├── file-operations.sh # 文件处理
│   ├── regex.sh           # 正则表达式
│   └── process.sh         # 进程管理
├── 03-tools/              # 实用工具
│   ├── backup.sh          # 备份工具
│   ├── log-analyzer.sh    # 日志分析
│   ├── system-monitor.sh  # 系统监控
│   └── batch-rename.sh    # 批量重命名
├── 04-exercises/          # 练习题
│   ├── problems/          # 题目
│   └── solutions/         # 参考答案
├── 05-best-practices/     # 最佳实践
│   ├── style-guide.md     # 编码规范
│   ├── security.md        # 安全指南
│   └── debugging.md       # 调试技巧
└── README.md
```

## 🚀 快速开始

### 环境要求
- Bash 4.0+
- Linux/Unix/macOS系统

### 使用方法

1. 克隆项目
```bash
git clone <repository-url>
cd shell-study
```

2. 赋予脚本执行权限
```bash
chmod +x 01-basics/*.sh
chmod +x 02-advanced/*.sh
chmod +x 03-tools/*.sh
```

3. 运行示例脚本
```bash
# 运行基础示例
./01-basics/variables.sh

# 运行进阶示例
./02-advanced/functions.sh

# 运行实用工具
./03-tools/backup.sh
```

## 📖 学习路径

### 第一阶段：基础语法（1-2周）
1. 变量和数据类型
2. 条件判断（if/case）
3. 循环语句（for/while/until）
4. 字符串操作
5. 命令行参数处理

### 第二阶段：进阶技巧（2-3周）
1. 函数定义与使用
2. 数组操作
3. 文件和目录操作
4. 正则表达式
5. 进程和任务管理

### 第三阶段：实战应用（2-4周）
1. 编写实用工具脚本
2. 系统管理自动化
3. 日志处理和分析
4. 定时任务和监控

### 第四阶段：最佳实践（持续）
1. 代码规范和风格
2. 安全性考虑
3. 错误处理和调试
4. 性能优化

## 💡 学习建议

1. **循序渐进**：按照目录顺序学习，不要跳过基础部分
2. **动手实践**：每个示例都要亲自运行和修改
3. **完成练习**：独立完成练习题，再参考答案
4. **阅读文档**：遇到不懂的命令使用 `man` 命令查看手册
5. **编写注释**：给自己的脚本添加清晰的注释
6. **代码复用**：学会使用函数和模块化思想

## 🛡️ 安全提示

运行Shell脚本时请注意：
- 仔细检查脚本内容后再执行
- 避免以root权限运行未验证的脚本
- 注意文件路径和权限设置
- 对用户输入进行验证和清理

## 📝 贡献指南

欢迎贡献代码和改进建议：
1. Fork本项目
2. 创建特性分支
3. 提交更改
4. 推送到分支
5. 创建Pull Request

## 📄 许可证

本项目采用MIT许可证，详见LICENSE文件。

## 📬 反馈与支持

如有问题或建议，欢迎提交Issue或Pull Request。

---

**Happy Scripting! 🎉**
