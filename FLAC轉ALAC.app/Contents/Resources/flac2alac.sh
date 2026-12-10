#!/bin/bash
# FLAC → ALAC (.m4a) 轉換器
# 用法: ./flac2alac.sh [-o 輸出資料夾] [-f] 檔案或資料夾...
#   -o DIR  指定輸出資料夾（預設：與原檔同一個資料夾）
#   -f      覆蓋已存在的 .m4a（預設：略過）
# 會保留標籤（歌名、歌手、專輯…）與專輯封面、原始取樣率與位元深度。

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

outdir=""
force=0
while getopts "o:fh" opt; do
  case $opt in
    o) outdir="$OPTARG" ;;
    f) force=1 ;;
    h|*) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  esac
done
shift $((OPTIND - 1))

if [ $# -eq 0 ]; then
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
fi

if command -v ffmpeg >/dev/null 2>&1; then
  engine=ffmpeg
else
  engine=afconvert   # macOS 內建，但不會保留封面與部分標籤
fi

ok=0; skipped=0; failed=0
failed_list=""

convert_one() {
  local in="$1" base dest out tmp
  base="$(basename "${in%.*}")"
  dest="${outdir:-$(dirname "$in")}"
  mkdir -p "$dest"
  out="$dest/$base.m4a"

  if [ -e "$out" ] && [ $force -eq 0 ]; then
    echo "略過（已存在）: $out"
    skipped=$((skipped + 1))
    return
  fi

  tmp="$dest/.$base.converting.m4a"
  echo "轉換中: $in"
  if [ $engine = ffmpeg ]; then
    ffmpeg -nostdin -hide_banner -loglevel error -y -i "$in" \
      -map 0:a:0 -map '0:v?' -c:a alac -c:v copy -disposition:v attached_pic \
      -map_metadata 0 -movflags +faststart "$tmp"
  else
    # 維持原始位元深度（ALAC flag: 1=16bit 2=20bit 3=24bit 4=32bit）
    local bits flag
    bits="$(afinfo "$in" 2>/dev/null | sed -n 's/^source bit depth: I\([0-9]*\).*/\1/p')"
    case "$bits" in 16) flag=1 ;; 20) flag=2 ;; 24) flag=3 ;; 32) flag=4 ;; *) flag=1 ;; esac
    afconvert -f m4af -d "alac/$flag" "$in" "$tmp"
  fi

  if [ $? -eq 0 ] && [ -s "$tmp" ]; then
    mv -f "$tmp" "$out"
    touch -r "$in" "$out"
    ok=$((ok + 1))
  else
    rm -f "$tmp"
    echo "失敗: $in" >&2
    failed=$((failed + 1))
    failed_list="$failed_list
  $in"
  fi
}

for item in "$@"; do
  if [ -d "$item" ]; then
    while IFS= read -r -d '' f; do
      convert_one "$f"
    done < <(find "$item" -type f -iname '*.flac' ! -name '._*' -print0 | sort -z)
  elif [ -f "$item" ]; then
    case "$(echo "$item" | tr '[:upper:]' '[:lower:]')" in
      *.flac) convert_one "$item" ;;
      *) echo "不是 FLAC，略過: $item"; skipped=$((skipped + 1)) ;;
    esac
  else
    echo "找不到: $item" >&2
    failed=$((failed + 1))
  fi
done

echo
echo "完成（引擎: ${engine}）：成功 ${ok}、略過 ${skipped}、失敗 ${failed}"
[ -n "$failed_list" ] && echo "失敗的檔案:${failed_list}"
[ $failed -eq 0 ]
