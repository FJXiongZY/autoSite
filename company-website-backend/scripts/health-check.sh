#!/bin/bash
# ============================================
# 大雄科技官网 - 健康检查脚本
# 用途: 检查官网运行状态
# 创建日期: 2026-03-31
# ============================================

# 配置
URL="http://www.daxiong.tech"
KEYWORD="大雄科技"
TIMEOUT=10
MAX_RESPONSE_TIME=3

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查结果
CHECK_STATUS=0

echo "=========================================="
echo "   大雄科技官网 - 健康检查"
echo "   检查时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
echo ""

# 检查1: HTTP状态码
echo "[检查1] HTTP状态码检查..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time $TIMEOUT "$URL")

if [ "$HTTP_CODE" -eq 200 ]; then
    echo -e "  ${GREEN}[PASS]${NC} - HTTP状态码: $HTTP_CODE"
else
    echo -e "  ${RED}[FAIL]${NC} - HTTP状态码: $HTTP_CODE (期望: 200)"
    CHECK_STATUS=1
fi
echo ""

# 检查2: 页面关键词
echo "[检查2] 页面关键词检查..."
PAGE_CONTENT=$(curl -s --max-time $TIMEOUT "$URL")

if echo "$PAGE_CONTENT" | grep -q "$KEYWORD"; then
    echo -e "  ${GREEN}[PASS]${NC} - 找到关键词: \"$KEYWORD\""
else
    echo -e "  ${RED}[FAIL]${NC} - 未找到关键词: \"$KEYWORD\""
    CHECK_STATUS=1
fi
echo ""

# 检查3: 响应时间
echo "[检查3] 响应时间检查..."
RESPONSE_TIME=$(curl -s -o /dev/null -w "%{time_total}" --max-time $TIMEOUT "$URL")

if (( $(echo "$RESPONSE_TIME < $MAX_RESPONSE_TIME" | bc -l) )); then
    echo -e "  ${GREEN}[PASS]${NC} - 响应时间: ${RESPONSE_TIME}s < ${MAX_RESPONSE_TIME}s"
else
    echo -e "  ${RED}[FAIL]${NC} - 响应时间: ${RESPONSE_TIME}s >= ${MAX_RESPONSE_TIME}s"
    CHECK_STATUS=1
fi
echo ""

# 检查4: 页面内容
echo "[检查4] 页面内容完整性..."
CONTENT_LENGTH=$(echo "$PAGE_CONTENT" | wc -c)
if [ "$CONTENT_LENGTH" -gt 1000 ]; then
    echo -e "  ${GREEN}[PASS]${NC} - 页面内容大小: $CONTENT_LENGTH bytes"
else
    echo -e "  ${YELLOW}[WARN]${NC} - 页面内容较小: $CONTENT_LENGTH bytes"
fi
echo ""

# 检查5: 页面标题
echo "[检查5] 页面标题检查..."
PAGE_TITLE=$(echo "$PAGE_CONTENT" | grep -oP '(?<=<title>).*?(?=</title>)')
if [ -n "$PAGE_TITLE" ]; then
    echo -e "  ${GREEN}[PASS]${NC} - 页面标题: \"$PAGE_TITLE\""
else
    echo -e "  ${YELLOW}[WARN]${NC} - 无法获取页面标题"
fi
echo ""

# 汇总结果
echo "=========================================="
echo "           检查结果汇总"
echo "=========================================="
if [ $CHECK_STATUS -eq 0 ]; then
    echo -e "  ${GREEN}[OK] 所有检查通过${NC}"
    echo "  官网运行正常"
    EXIT_CODE=0
else
    echo -e "  ${RED}[ERROR] 存在检查失败项${NC}"
    echo "  请检查官网状态"
    EXIT_CODE=1
fi
echo ""
echo "  检查URL: $URL"
echo "  完成时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="

exit $EXIT_CODE
