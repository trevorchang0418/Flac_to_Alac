# FLAC 轉 ALAC

把 FLAC 無損音檔轉成 Apple 無損（ALAC，副檔名 `.m4a`），可直接放進 Apple Music / iPhone。
音質完全無損，並保留：歌名、歌手、專輯、曲目等標籤、專輯封面、原始取樣率與位元深度（例如 24bit/96kHz）。

## 方法一：用 App（最簡單）

- **拖放**：把 FLAC 檔案、或整個資料夾（會包含子資料夾），拖到 `FLAC轉ALAC.app` 圖示上。
- **雙擊**：打開 App → 選「選擇檔案」或「選擇資料夾」。

轉換時會出現進度條，完成後會顯示成功／略過／失敗的數量。
轉好的 `.m4a` 會放在**原本 FLAC 的同一個資料夾**，原始 FLAC 不會被刪除或修改。
如果同名 `.m4a` 已經存在會自動略過，所以重複執行也沒關係。

> 小技巧：把 App 拖到「應用程式」資料夾或 Dock，以後直接把音樂拖到 Dock 圖示上就能轉。
>
> 第一次打開時如果 macOS 說「無法驗證開發者」：在 App 上按右鍵 →「打開」→「打開」即可，只需要一次。

## 方法二：用終端機

```bash
./flac2alac.sh 歌曲.flac                  # 轉單一檔案
./flac2alac.sh ~/Music/某張專輯            # 轉整個資料夾（含子資料夾）
./flac2alac.sh -o ~/Desktop/ALAC ~/Music   # 指定輸出資料夾
./flac2alac.sh -f 歌曲.flac               # 覆蓋已存在的 .m4a
```

## 轉換引擎

- 有安裝 **ffmpeg**（你的電腦已經有了，`/opt/homebrew/bin/ffmpeg`）→ 使用 ffmpeg，會完整保留標籤與封面。
- 沒有 ffmpeg → 自動改用 macOS 內建的 `afconvert`，音質一樣無損，但**封面與部分標籤可能不會保留**。
  要安裝 ffmpeg：`brew install ffmpeg`

## 資料夾內容

| 檔案 | 說明 |
|---|---|
| `FLAC轉ALAC.app` | 圖形介面 App（已內含轉換腳本，可以單獨複製到別處使用） |
| `flac2alac.sh` | 命令列轉換腳本 |
| `src/` | App 的原始碼；修改後執行 `bash src/build_app.sh` 重新建置 App |
