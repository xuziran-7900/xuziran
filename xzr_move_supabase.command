#!/bin/bash
# xzr_move_supabase.command — 一键把 Supabase 课程内容从 Visual.x 迁出到同级 supabase-xzr 文件夹
# 作者: 徐子然 (xu-ziran) | 学号: 24002120223 | 日期: 2026-11-27
# 用法: 在访达中双击本文件即可自动执行
set -e

SRC="/Users/xuziran/Desktop/Visual.x"
DST="/Users/xuziran/Desktop/supabase-xzr"

echo "====== 开始迁移 Supabase 课程内容 ======"

# 1) 目标文件夹就绪（已存在则复用）
mkdir -p "$DST/.trae/skills"
cd "$SRC"

# 2) 逐项搬迁（存在才搬，重复运行不出错）
for item in supabase-xzr.md .vscode .agents .claude agent skills skills-lock.json; do
    if [ -e "$SRC/$item" ]; then
        mv "$SRC/$item" "$DST/"
        echo "  已搬: $item"
    fi
done
if [ -f "$SRC/.trae/mcp.json" ]; then
    mv "$SRC/.trae/mcp.json" "$DST/.trae/"
    echo "  已搬: .trae/mcp.json"
fi
for sk in supabase supabase-postgres-best-practices; do
    if [ -d "$SRC/.trae/skills/$sk" ]; then
        mv "$SRC/.trae/skills/$sk" "$DST/.trae/skills/"
        echo "  已搬: .trae/skills/$sk"
    fi
done

# 3) 新项目规则文件
cat > "$DST/AGENTS.md" << 'AGENTS_EOF'
# AGENTS.md — supabase-xzr 项目规则（AI 必读）

- 所有者: 徐子然 (xu-ziran) | 学号: 24002120223
- 定位: Supabase 课程实践项目（58同城主题）
- 云端库: project_ref=vrufqiqttyzwlrpvasjw | URL https://vrufqiqttyzwlrpvasjw.supabase.co
- 已建: xzr_houses / xzr_jobs / xzr_secondhand 三张表（RLS 开启，匿名只读，写入仅 service_role），各 8 条中文数据
- MCP 配置: .trae/mcp.json（Trae 项目级，键名 mcpServers）+ .vscode/mcp.json（VS Code 格式）
- 在 Trae 打开本文件夹后需开启「启用项目级 MCP」并完成 supabase OAuth 授权
- anon key 可放前端（公开密钥）；service_role/secret key 与数据库密码绝不入代码、绝不入 git
- CSS 类名/JS 变量/函数/表名一律 xzr_ 前缀；文件头注释块含姓名/学号/时间/大模型
- xuziran_prompt.md 追加式记录每次开发指令
AGENTS_EOF

cat > "$DST/xuziran_prompt.md" << 'PROMPT_EOF'
# supabase-xzr 提示词审计日志（追加写入，禁止覆盖）

---

- **时间**: 2026-11-27
- **模型**: Trae (proprietary model from Trae team)
- **提示词内容**:

把今天做的supbase全都移过去 → 从 Visual.x 迁出全部 Supabase 课程内容（文档/MCP 配置/Agent Skills），独立建仓 supabase-xzr
PROMPT_EOF

# 4) 新项目独立 git 仓库
cd "$DST"
if [ ! -d .git ]; then
    git init -q
    git add -A
    git commit -qm "chore: Supabase 课程实践项目初始化（MCP 配置/Agent Skills/建库文档）"
    echo "  supabase-xzr 已建独立仓库并完成首次提交"
else
    git add -A
    git diff --cached --quiet || git commit -qm "chore: 迁移内容更新"
fi

# 5) Visual.x 记录迁出
cd "$SRC"
git add -A
git diff --cached --quiet || git commit -qm "refactor: Supabase 课程内容迁出为独立同级项目 supabase-xzr"
echo "  Visual.x 已记录迁出提交"

echo ""
echo "====== ✅ 迁移完成 ======"
echo "新项目位置: $DST"
echo ""
echo "提醒: 之后做 Supabase 作业，在 Trae 里打开 supabase-xzr 文件夹，"
echo "并重新开启「启用项目级 MCP」开关（配置跟文件夹走）。"
echo ""
read -p "按回车键关闭此窗口..."
