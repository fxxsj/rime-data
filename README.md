# Rime 091 五笔输入法配置

这是一个支持多平台的 Rime 输入法配置方案，提供 **091 五笔** 输入方案，适用于：
- 🐧 **Linux** (Ibus/中州韵)
- 🪟 **Windows** (小狼毫)
- 🍎 **macOS** (鼠须管)

## 特性

- ✅ **091 五笔** - 经典的五笔输入方案
- ✅ **五笔拼音混输** - 支持五笔和拼音混合输入
- ✅ **简入繁出** - 支持简体输入、繁体输出
- ✅ **拼音输入** - 内置简体拼音方案
- ✅ **Z 键反查** - 忘记编码时用拼音查找
- ✅ **日期时间** - 输入 `date`/`time`/`week` 获取当前信息
- ✅ **计算器** - 输入 `jsq表达式` 快速计算
- ✅ **跨平台一致** - 三平台核心配置一致，体验统一

## 快速开始

### 自动安装（推荐）

```bash
# 运行自动安装脚本（自动备份旧配置）
bash copy_to_system.sh
```

### Linux (Ibus)

```bash
# 1. 安装 ibus-rime
sudo apt install ibus-rime

# 2. 运行安装脚本
bash copy_to_system.sh

# 3. 部署配置
killall ibus-daemon && ibus-daemon -drx &

# 4. 添加输入法（在系统设置中）
# 系统设置 → 输入法 → 添加 → Chinese (Rime)
```

### Windows (小狼毫)

1. 安装小狼毫 [下载地址](https://rime.im/download/)
2. 运行安装脚本：
   ```bash
   copy_to_system.sh %APPDATA%\Rime
   ```
3. 右击状态栏中的小狼毫图标 → 选择"重新部署"

### macOS (鼠须管)

1. 安装鼠须管 [下载地址](https://rime.im/download/)
2. 运行安装脚本：
   ```bash
   copy_to_system.sh ~/Library/Rime
   ```
3. 点击状态栏上的输入法图标 → 选择"部署"

## 文件结构

```
rime-data/
├── README.md                      # 项目说明
├── copy_to_system.sh              # 自动安装脚本（支持备份）
├── docs/                          # 文档目录
│   └── 全平台安装指南.md          # 快速安装和使用
├── default.custom.yaml            # 全局配置（跨平台通用）
├── user.yaml                      # 用户配置
├── weasel.custom.yaml             # Windows 专用配置（界面样式）
├── squirrel.custom.yaml           # macOS 专用配置（界面样式）
├── ibus.custom.yaml               # Linux 专用配置（已简化）
├── wubi091.schema.yaml            # 091五笔方案
├── wubi091_pinyin.schema.yaml     # 五笔拼音混输
├── wubi091_trad_pinyin.schema.yaml # 简入繁出
├── pinyin_simp.schema.yaml        # 简体拼音方案
├── wubi091.dict.yaml              # 五笔主词库
├── wubi091_z.dict.yaml            # Z键词库
├── wubi091_user.dict.yaml         # 用户词库
├── pinyin_simp.dict.yaml          # 拼音词库
└── lua/                           # Lua 脚本
    ├── wubi091_calculator.lua     # 计算器
    ├── wubi091_date_translator.lua # 日期时间
    ├── wubi091_single_char_first_filter.lua # 单字优先
    └── wubi091_single_char_only.lua # 纯单字
```

## 输入方案

| 方案 | 说明 |
|------|------|
| `wubi091` | 091 五笔（默认） |
| `wubi091_pinyin` | 五笔拼音混输 |
| `wubi091_trad_pinyin` | 五笔拼音混输（简入繁出） |
| `pinyin_simp` | 简体拼音 |

## 常用快捷键

| 快捷键 | 功能 |
|--------|------|
| `Control+0` 或 `Shift+Control+0` | 打开输入法菜单 |
| `;` | 选择第 2 个候选词 |
| `'` | 选择第 3 个候选词 |
| `[` / `]` | 翻页 |
| `Tab` / `Shift+Tab` | 翻页 |
| `Z + 拼音` | 拼音反查（查找五笔编码） |
| `Caps Lock` | 中英文切换（Windows/Linux） |

## 高级功能

### 1. 日期、时间、星期

输入以下关键词获取当前信息：
- `date` - 日期（2026年01月13日 / 2026-01-13）
- `time` - 时间（10:00 / 10:00:00）
- `week` - 星期（周一 / 星期一）

### 2. 计算器

以 `jsq` 开头，输入计算表达式：
- `jsq56*34` = 1904
- `jsq24/1024` = 0.0234375

### 3. Z键拼音反查

`Z + 拼音` - 查找五笔编码

### 4. 简入繁出

通过输入法菜单切换方案：
- `wubi091_trad_pinyin` - 简入繁出

支持多种繁体转换：
- 简体 → 繁体
- 简体 → 香港繁体
- 简体 → 台湾繁体

## 配置管理

### 修改候选词数量

编辑 `default.custom.yaml`：
```yaml
menu:
  page_size: 9  # 候选词数量（最多 10 个）
```

### 启用回车清码

编辑 `default.custom.yaml`，取消注释：
```yaml
key_binder:
  bindings:
    - {accept: Return, send: Escape, when: composing}
```

### 开启编码提示

编辑 `wubi091.schema.yaml`，注释掉 `comment_format` 行：
```yaml
translator:
  # comment_format:  # 注释掉此行
  #   - xform/.+//
```

### 单字模式

编辑 `wubi091.schema.yaml`，取消注释需要的行：
```yaml
filters:
  - lua_filter@*wubi091_single_char_first_filter  # 单字优先
  # - lua_filter@*wubi091_single_char_only         # 纯单字
```

## 备份和恢复

### 自动备份

运行 `copy_to_system.sh` 脚本时，会自动备份目标目录中的旧配置：
- 备份位置：`脚本所在目录/backups/`
- 备份命名：`rime_backup_年月日_时分秒`

### 手动备份

```bash
# Linux
cp -r ~/.config/ibus/rime ~/.config/ibus/rime.backup

# macOS
cp -r ~/Library/Rime ~/Library/Rime.backup

# Windows
# 右击状态栏中的小狼毫图标 → 用户文件夹，复制整个文件夹
```

### 恢复备份

```bash
# 恢复最近的备份
LATEST_BACKUP=$(ls -t backups | head -1)
cp -r "backups/$LATEST_BACKUP"/* ~/.config/ibus/rime/

# 重新部署
rime_deployer
```

## 常见问题

### Q: 为什么没有 installation.yaml 文件？

**A:** `installation.yaml` 是 Rime 输入法程序**自动生成**的安装信息文件，用于记录：
- 发行版信息（Ibus/小狼毫/鼠须管）
- 安装时间和版本
- Rime 版本号

这个文件会在首次部署配置时自动生成，**不需要**包含在配置包中。

### Q: 配置不生效？

**A:**
1. 确认已复制文件到正确的目录
2. 重新部署配置
3. 检查配置文件语法（确保没有缩进错误）

### Q: 如何添加自定义词库？

**A:** 有两种方法：

**方法 1: 手动添加**
1. 编辑 `wubi091_user.dict.yaml`
2. 添加词条，格式：`文字<TAB>编码<TAB>权重`
3. 部署配置

**方法 2: 使用工具**
推荐使用 [五笔词条工具](https://github.com/KyleBing/wubi-dict-editor)

### Q: Linux 界面样式如何修改？

**A:** Linux (Ibus) 的界面样式由桌面环境决定，YAML 配置通常无效：
- GNOME：通过桌面主题设置调整
- KDE：通过系统设置调整
- XFCE：通过外观设置调整

### Q: Windows/macOS 如何修改界面样式？

**A:**
- **Windows:** 编辑 `weasel.custom.yaml`，修改 `style.color_scheme`
- **macOS:** 编辑 `squirrel.custom.yaml`，修改 `style.color_scheme`

### Q: 词库如何更新？

**A:**
1. 从项目仓库下载最新版本
2. 替换 `wubi091.dict.yaml`
3. 运行 `bash copy_to_system.sh`（会自动备份旧配置）
4. 部署配置

### Q: Lua 脚本不工作？

**A:** 检查 Lua 是否已安装：
```bash
# Linux
sudo apt install lua5.4

# macOS
brew install lua

# Windows
Lua 通常已内置
```

## 平台配置目录

| 平台 | 配置目录 |
|------|----------|
| Linux | `~/.config/ibus/rime/` |
| Windows | `%APPDATA%\Rime` |
| macOS | `~/Library/Rime` |

## 相关链接

### 工具链接
- [五笔码表助手](https://github.com/KyleBing/wubi-dict-editor)

### 资源链接
- [Rime GitHub](https://github.com/rime)
- [Rime 官网](https://rime.im/)
- [Rime 输入方案集合](https://github.com/rime/plum)
- [Rime 官方五笔方案](https://github.com/rime/rime-wubi)

### 配置教程链接
- [中英切换自定义](https://gist.github.com/lotem/2981316)
- [简繁配置说明](https://github.com/rime/home/issues/420)

## 支持

如有问题，请在项目仓库提出 Issue 

---

**版本：** 202001
**更新日期：** 2026-01-13
