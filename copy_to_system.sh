#!/bin/bash
# 将 Rime 配置文件复制到系统目录
# 支持全平台使用：Linux (Ibus), Windows (Weasel), macOS (Squirrel)

SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"

# 自动检测平台并设置默认目录
PLATFORM=""
TARGET_DIR="$1"

if [ -z "$TARGET_DIR" ]; then
    # 自动检测操作系统
    case "$(uname -s)" in
        Linux*)
            TARGET_DIR="$HOME/.config/ibus/rime"
            PLATFORM="linux"
            ;;
        Darwin*)
            TARGET_DIR="$HOME/Library/Rime"
            PLATFORM="macos"
            ;;
        MINGW*|MSYS*|CYGWIN*)
            TARGET_DIR="$APPDATA/Rime"
            PLATFORM="windows"
            ;;
        *)
            TARGET_DIR="$HOME/.config/ibus/rime"
            PLATFORM="linux"
            ;;
    esac
else
    # 手动指定目录，根据路径判断平台
    if [[ "$TARGET_DIR" == *"ibus"* ]]; then
        PLATFORM="linux"
    elif [[ "$TARGET_DIR" == *"Rime"* ]]; then
        PLATFORM="macos"
    elif [[ "$TARGET_DIR" == *"AppData"* ]] || [[ "$TARGET_DIR" == *"Rime"* ]]; then
        PLATFORM="windows"
    else
        PLATFORM="linux"
    fi
fi

echo "=================================="
echo "Rime 配置文件复制工具"
echo "=================================="
echo "源目录: $SOURCE_DIR"
echo "目标目录: $TARGET_DIR"
echo "平台: $PLATFORM"
echo "=================================="
echo ""

# 检查源目录是否存在
if [ ! -d "$SOURCE_DIR" ]; then
    echo "错误: 源目录不存在: $SOURCE_DIR"
    exit 1
fi

# 创建备份目录（在脚本目录下）
BACKUP_DIR="$SOURCE_DIR/backups"
mkdir -p "$BACKUP_DIR"

# 检查目标目录是否存在，如果存在则备份
if [ -d "$TARGET_DIR" ]; then
    echo "检测到目标目录已存在，准备备份..."
    
    # 生成备份文件夹名（带时间戳）
    BACKUP_NAME="rime_backup_$(date +%Y%m%d_%H%M%S)"
    BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"
    
    echo "  备份路径: $BACKUP_PATH"
    
    # 备份目标目录
    if [ "$PLATFORM" = "linux" ]; then
        sudo mkdir -p "$BACKUP_PATH"
        sudo cp -r "$TARGET_DIR"/* "$BACKUP_PATH/" 2>/dev/null
    else
        mkdir -p "$BACKUP_PATH"
        cp -r "$TARGET_DIR"/* "$BACKUP_PATH/" 2>/dev/null
    fi
    
    echo "  ✓ 已备份旧配置到: $BACKUP_NAME"
    
    # 统计备份的文件数量
    BACKUP_FILE_COUNT=$(find "$BACKUP_PATH" -type f 2>/dev/null | wc -l)
    echo "  ✓ 备份文件数量: $BACKUP_FILE_COUNT 个"
    
    # 清空目标目录（保留目录结构）
    echo ""
    echo "清理目标目录..."
    if [ "$PLATFORM" = "linux" ]; then
        sudo rm -f "$TARGET_DIR"/*.{yaml,dict,schema} 2>/dev/null
        sudo rm -rf "$TARGET_DIR"/{lua,opencc,userdb} 2>/dev/null
    else
        rm -f "$TARGET_DIR"/*.{yaml,dict,schema} 2>/dev/null
        rm -rf "$TARGET_DIR"/{lua,opencc,userdb} 2>/dev/null
    fi
    echo "  ✓ 目标目录已清空"
else
    echo "目标目录不存在，将创建新目录..."
fi

# 创建目标目录
if [ "$PLATFORM" = "linux" ]; then
    sudo mkdir -p "$TARGET_DIR"
else
    mkdir -p "$TARGET_DIR"
fi

echo ""
echo "正在复制配置文件..."

# 复制核心配置文件
echo "  [1/4] 复制核心配置..."
if [ "$PLATFORM" = "linux" ]; then
    sudo cp "$SOURCE_DIR"/default.custom.yaml "$TARGET_DIR/"
    sudo cp "$SOURCE_DIR"/user.yaml "$TARGET_DIR/"
else
    cp "$SOURCE_DIR"/default.custom.yaml "$TARGET_DIR/"
    cp "$SOURCE_DIR"/user.yaml "$TARGET_DIR/"
fi

# 复制方案文件
echo "  [2/4] 复制输入方案..."
if [ "$PLATFORM" = "linux" ]; then
    sudo cp "$SOURCE_DIR"/*.schema.yaml "$TARGET_DIR/"
else
    cp "$SOURCE_DIR"/*.schema.yaml "$TARGET_DIR/"
fi

# 初始化用户词库（从 .example 模板创建，不覆盖已有文件）
for example_file in "$SOURCE_DIR"/*.dict.yaml.example; do
    [ -f "$example_file" ] || continue
    dict_file="${example_file%.example}"
    if [ ! -f "$dict_file" ]; then
        cp "$example_file" "$dict_file"
        echo "    ✓ 已从模板创建: $(basename "$dict_file")"
    fi
done

# 复制词库文件
echo "  [3/4] 复制词库..."
if [ "$PLATFORM" = "linux" ]; then
    sudo cp "$SOURCE_DIR"/*.dict.yaml "$TARGET_DIR/"
else
    cp "$SOURCE_DIR"/*.dict.yaml "$TARGET_DIR/"
fi

# 复制平台特定配置
echo "  [4/4] 复制平台特定配置..."
if [ "$PLATFORM" = "windows" ] && [ -f "$SOURCE_DIR/weasel.custom.yaml" ]; then
    cp "$SOURCE_DIR"/weasel.custom.yaml "$TARGET_DIR/"
    echo "    ✓ Windows 配置已复制"
elif [ "$PLATFORM" = "macos" ] && [ -f "$SOURCE_DIR/squirrel.custom.yaml" ]; then
    cp "$SOURCE_DIR"/squirrel.custom.yaml "$TARGET_DIR/"
    echo "    ✓ macOS 配置已复制"
elif [ "$PLATFORM" = "linux" ] && [ -f "$SOURCE_DIR/ibus.custom.yaml" ]; then
    if [ "$PLATFORM" = "linux" ]; then
        sudo cp "$SOURCE_DIR"/ibus.custom.yaml "$TARGET_DIR/"
    else
        cp "$SOURCE_DIR"/ibus.custom.yaml "$TARGET_DIR/"
    fi
    echo "    ✓ Linux 配置已复制"
else
    echo "    ✓ 使用默认配置"
fi

# 复制 Lua 脚本（如果存在）
if [ -d "$SOURCE_DIR/lua" ]; then
    echo ""
    echo "复制 Lua 脚本目录..."
    if [ "$PLATFORM" = "linux" ]; then
        sudo mkdir -p "$TARGET_DIR/lua"
        sudo cp -r "$SOURCE_DIR/lua"/* "$TARGET_DIR/lua/"
    else
        mkdir -p "$TARGET_DIR/lua"
        cp -r "$SOURCE_DIR/lua"/* "$TARGET_DIR/lua/"
    fi
fi

# 设置正确的权限
if [ "$PLATFORM" = "linux" ]; then
    echo ""
    echo "设置文件权限..."
    sudo chmod 644 "$TARGET_DIR"/*.yaml 2>/dev/null
    sudo chmod 755 "$TARGET_DIR/lua" 2>/dev/null
    sudo chmod 644 "$TARGET_DIR/lua"/*.lua 2>/dev/null
fi

echo ""
echo "=================================="
echo "✓ 复制完成！"
echo "=================================="
echo ""
echo "已复制的文件："
ls -lh "$TARGET_DIR"/*.yaml "$TARGET_DIR"/*.dict.yaml "$TARGET_DIR"/*.schema.yaml 2>/dev/null | awk '{print $9, "("$5")"}' | grep -E "(wubi091|pinyin_simp|default.custom|user)" || true

echo ""
echo "下一步："

if [ "$PLATFORM" = "linux" ]; then
    echo "1. 重启 IBus:"
    echo "   killall ibus-daemon && ibus-daemon -drx &"
    echo "   或者通过输入法菜单选择'部署'"
    echo ""
    echo "2. 切换到 Rime 输入法"
    echo ""
    echo "3. 按 Control+0 打开菜单，验证方案是否可用"
elif [ "$PLATFORM" = "macos" ]; then
    echo "1. 点击状态栏上的输入法图标"
    echo "2. 选择 '部署' (Deploy)"
    echo "   或者使用快捷键: Control + Option + ~"
    echo ""
    echo "3. 重启输入法"
    echo ""
    echo "4. 验证方案是否可用"
elif [ "$PLATFORM" = "windows" ]; then
    echo "1. 右击状态栏中的小狼毫输入法图标"
    echo "2. 选择 '重新部署'"
    echo ""
    echo "3. 验证方案是否可用"
fi

echo ""
echo "详细说明请查看: docs/全平台安装指南.md"
echo ""
echo "备份文件保存在: $BACKUP_DIR/"
echo ""
echo "最近的备份："
ls -lt "$BACKUP_DIR" 2>/dev/null | head -6 | grep -E "^d" | awk '{print "  " $9, "("$6" "$7" "$8")"}' || echo "  (暂无备份)"