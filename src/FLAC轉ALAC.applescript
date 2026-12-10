-- FLAC 轉 ALAC：把 FLAC 檔案或資料夾拖到 App 圖示上，或雙擊 App 選擇檔案

on run
	set choice to button returned of (display dialog "要轉換 FLAC 檔案還是整個資料夾？" & return & return & "（也可以直接把檔案或資料夾拖到 App 圖示上）" buttons {"取消", "選擇資料夾", "選擇檔案"} default button "選擇檔案" cancel button "取消" with title "FLAC 轉 ALAC")
	if choice is "選擇檔案" then
		set theItems to choose file with prompt "選擇要轉換的 FLAC 檔案（可多選）" of type {"org.xiph.flac", "flac"} with multiple selections allowed
	else
		set theItems to choose folder with prompt "選擇包含 FLAC 的資料夾（會包含子資料夾）" with multiple selections allowed
	end if
	convertItems(theItems)
end run

on open theItems
	convertItems(theItems)
end open

on convertItems(theItems)
	set scriptPath to POSIX path of (path to resource "flac2alac.sh")

	-- 展開資料夾，列出所有 FLAC 檔
	set args to ""
	repeat with f in theItems
		set args to args & " " & quoted form of POSIX path of f
	end repeat
	set listing to do shell script "for p in" & args & "; do if [ -d \"$p\" ]; then find \"$p\" -type f -iname '*.flac' ! -name '._*' | sort; else case \"$(echo \"$p\" | tr A-Z a-z)\" in *.flac) echo \"$p\";; esac; fi; done"
	if listing is "" then
		display dialog "沒有找到任何 FLAC 檔案。" buttons {"好"} default button 1 with icon caution with title "FLAC 轉 ALAC"
		return
	end if
	set flacFiles to paragraphs of listing
	set total to count of flacFiles

	set progress total steps to total
	set progress completed steps to 0
	set progress description to "正在轉換 FLAC → ALAC…"

	set okCount to 0
	set skipCount to 0
	set failList to {}
	repeat with i from 1 to total
		set p to item i of flacFiles
		set progress additional description to "(" & i & "/" & total & ") " & (do shell script "basename " & quoted form of p)
		try
			set out to do shell script "/bin/bash " & quoted form of scriptPath & " " & quoted form of p
			if out contains "略過（已存在）" then
				set skipCount to skipCount + 1
			else
				set okCount to okCount + 1
			end if
		on error
			set end of failList to p
		end try
		set progress completed steps to i
	end repeat

	set msg to "轉換完成！" & return & return & "成功：" & okCount & return & "略過（已有 .m4a）：" & skipCount & return & "失敗：" & (count of failList)
	if (count of failList) > 0 then
		set AppleScript's text item delimiters to return
		set msg to msg & return & return & "失敗的檔案：" & return & (failList as text)
		set AppleScript's text item delimiters to ""
	end if
	set msg to msg & return & return & "轉好的 .m4a 會放在原本 FLAC 的同一個資料夾。"
	display dialog msg buttons {"好"} default button 1 with title "FLAC 轉 ALAC"
end convertItems
