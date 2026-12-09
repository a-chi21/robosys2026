#!/bin/bash
# SPDX-FileCopyrightText: 2026 Mao Kaifuchi
# SPDX-License-Identifier: BSD-3-Clause

ng () {
    echo ${1}行目のテスト失敗
    res=1
}

res=0

### 通常の入力 ###
# 出力が期待どおりの内容と完全に一致する
expected="小吉 ─ 小さな決断が、のちに効いてくる。
願望: ひとつに絞ると吉
待人: 気を許せる相手と
旅  : 日帰りがちょうどいい"
out=$(echo "明日の会議" | ./omikuji)
[ "$?" = 0 ] || ng "$LINENO"
[ "$out" = "$expected" ] || ng "$LINENO"

# 前後の空白は無視される（同じ結果になる）
out=$(echo "  明日の会議  " | ./omikuji)
[ "$out" = "$expected" ] || ng "$LINENO"

# 別の入力でも、1行目が6種類の運勢のどれかで始まり、出力が4行ある
out=$(echo "散歩" | ./omikuji)
echo "$out" | head -n 1 | grep -qE "^(大吉|中吉|小吉|吉|末吉|凶) ─ " || ng "$LINENO"
[ "$(echo "$out" | wc -l)" = 4 ] || ng "$LINENO"

### 異常な入力 ###
# 空入力: 終了コード1、標準出力は空
out=$(echo "" | ./omikuji 2>/dev/null)
[ "$?" = 1 ] || ng "$LINENO"
[ -z "$out" ] || ng "$LINENO"

# 空入力: 標準エラー出力にメッセージが出る
err=$(echo "" | ./omikuji 2>&1 >/dev/null)
[ "$err" = "omikuji: 標準入力が空です。願い事を入力してください。" ] || ng "$LINENO"

### HTML出力 ###
out=$(echo "明日の会議" | ./omikuji --html)
[ "$?" = 0 ] || ng "$LINENO"
echo "$out" | grep -q "小さな決断が、のちに効いてくる。" || ng "$LINENO"
echo "$out" | grep -q "ひとつに絞ると吉" || ng "$LINENO"
# プレースホルダが置換されずに残っていない
echo "$out" | grep -q "{{" && ng "$LINENO"

[ "$res" = 0 ] && echo OK
exit $res
