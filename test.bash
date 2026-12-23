#!/bin/bash -xv
# SPDX-FileCopyrightText: 2026 Ryota Mino
# SPDX-License-Identifier: BSD-3-Clause

ng () {
    echo "${1}行目が違うよ"
    res=1
}

res=0

### 正常系: 西暦 -> 和暦 ###
out=$(echo "2026年11月25日" | ./wareki)
[ "${out}" = "令和8年11月25日" ] || ng "$LINENO"

### 正常系: 全元号の境界年（1年表記） ###
out=$(printf "1868年\n1912年\n1926年\n1989年\n2019年\n" | ./wareki)
[ "${out}" = $'明治1年\n大正1年\n昭和1年\n平成1年\n令和1年' ] || ng "$LINENO"

### 正常系: 元年オプション (-g) ###
out=$(echo "2019年5月1日" | ./wareki -g)
[ "${out}" = "令和元年5月1日" ] || ng "$LINENO"

### 正常系: 改元日の境界値（月日まで正確に判定） ###
out=$(printf "1989年1月7日\n1989年1月8日\n2019年4月30日\n2019年5月1日\n" | ./wareki)
[ "${out}" = $'昭和64年1月7日\n平成1年1月8日\n平成31年4月30日\n令和1年5月1日' ] || ng "$LINENO"

out=$(printf "1989年1月7日\n1989年1月8日\n2019年4月30日\n2019年5月1日\n" | ./wareki -g)
[ "${out}" = $'昭和64年1月7日\n平成元年1月8日\n平成31年4月30日\n令和元年5月1日' ] || ng "$LINENO"

### 正常系: 和暦 -> 西暦 (-r) ###
out=$(printf "昭和64年\n平成元年\n令和8年\n" | ./wareki -r)
[ "${out}" = $'1989年\n1989年\n2026年' ] || ng "$LINENO"

### 正常系: 年を含まない文字列はそのまま出力 ###
out=$(echo "こんにちは世界" | ./wareki)
[ "${out}" = "こんにちは世界" ] || ng "$LINENO"

### 異常系: 空入力 ###
out=$(printf "" | ./wareki 2>/dev/null)
[ "$?" = 1 ] || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

### 異常系: 明治より前の西暦 ###
out=$(echo "1867年" | ./wareki 2>/dev/null)
[ "$?" = 1 ] || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

### 異常系: 存在しない和暦の年 (-r) ###
out=$(echo "昭和70年" | ./wareki -r 2>/dev/null)
[ "$?" = 1 ] || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

out=$(echo "令和0年" | ./wareki -r 2>/dev/null)
[ "$?" = 1 ] || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

### 異常系: 不正なオプション ###
out=$(echo "2026年" | ./wareki --unknown 2>/dev/null)
[ "$?" = 2 ] || ng "$LINENO"
[ "${out}" = "" ] || ng "$LINENO"

[ "${res}" = 0 ] && echo OK
exit $res
