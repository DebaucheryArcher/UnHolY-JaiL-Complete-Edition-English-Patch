@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
echo.
echo   UnHolY JaiL  /  Complete Edition 1.21
echo   English Patch v1.0.0  /  Online installer  /  Adults only
echo   English translation by ChatGPT
echo   Playtesting by Leonora's Debauchery
echo.
echo   The original Japanese window menu is kept for compatibility.
echo   Close the game before making changes.
echo   Option 1 downloads about 3.6 MB from GitHub on first use.
echo   Moved the game folder? Choose 3, then run this again and choose 1.
echo.
echo   [1] Install or update the English patch
echo   [2] Switch back to Japanese
echo   [3] Restore the original 1.21 executable
echo   [4] Exit
echo.
set "UHJ_MODE="
set /p "UHJ_MODE=  Select 1, 2, 3 or 4: "
call :download
if errorlevel 1 goto failed
set "UHJ_STEP=pre"
call :ui
if "%errorlevel%"=="2" goto done
if errorlevel 1 goto failed
echo   Preparing the game files...
call :prepare
if errorlevel 1 goto failed
set "UHJ_STEP=apply"
echo   Installing English text and graphics...
call :ui
if "%errorlevel%"=="2" goto done
echo   Installation incomplete. Keep the original backup and receipt.
:failed
popd
pause
exit /b 1
:done
popd
pause
exit /b 0

:ui
powershell.exe -NoLogo -NoProfile -NonInteractive -Command ^
 "$ErrorActionPreference='Stop';" ^
 "$root=[IO.Directory]::GetCurrentDirectory();" ^
 "$exe=[IO.Path]::Combine($root,'UnHolY JaiL.exe');" ^
 "$save=[IO.Path]::Combine($root,'savedata.ini');" ^
 "$bak=$exe+'.before-en.bak';" ^
 "$receipt=$exe+'.en.sha256';" ^
 "$orig='1DBA44BE0FE2DB7B0B81D8805F804325682996B1E59B5CFB49AF1180A3308A07';" ^
 "$tmp=$exe+'.'+[guid]::NewGuid().ToString('N')+'.tmp';" ^
 "function Digest([byte[]]$b){$s=[Security.Cryptography.SHA256]::Create();try{return [BitConverter]::ToString($s.ComputeHash($b)).Replace('-','')}finally{$s.Dispose()}}" ^
 "function Put32($b,$p,[int]$x){[BitConverter]::GetBytes($x).CopyTo($b,$p)}" ^
 "function UnpackIni($b,$p,$n){$s=[IO.MemoryStream]::new($b,($p+2),($n-6),$false);$z=[IO.Compression.DeflateStream]::new($s,[IO.Compression.CompressionMode]::Decompress);$t=[IO.MemoryStream]::new();try{$z.CopyTo($t);return ,$t.ToArray()}finally{$z.Dispose();$s.Dispose();$t.Dispose()}}" ^
 "function NewFile($p,$b){$s=[IO.File]::Open($p,'CreateNew','Write','None');try{$s.Write($b,0,$b.Length);$s.Flush($true)}finally{$s.Dispose()}}" ^
 "try{" ^
 "function Size($b,$p){[BitConverter]::ToInt32($b,$p)}" ^
 "function JoinGame($a,$rt){" ^
 "$n=$rt.Length;" ^
 "$old=Size $a 394808;" ^
 "$diff=$n-$old;" ^
 "$r=[byte[]]::new($a.Length+$diff);" ^
 "[Array]::Copy($a,$r,394808);" ^
 "Put32 $r 394808 $n;" ^
 "Put32 $r 394764 ((Size $a 394764)+$diff);" ^
 "$rt.CopyTo($r,394812);" ^
 "[Array]::Copy($a,(394812+$old),$r,(394812+$n),($a.Length-394812-$old));" ^
 "return ,$r;" ^
 "};" ^
 "function ZipText($m){" ^
 "$mem=[IO.MemoryStream]::new();" ^
 "$mem.WriteByte(120);" ^
 "$mem.WriteByte(156);" ^
 "$z=[IO.Compression.DeflateStream]::new($mem,[IO.Compression.CompressionLevel]::Optimal,$true);" ^
 "$z.Write($m,0,$m.Length);" ^
 "$z.Close();" ^
 "$a=1;" ^
 "$b=0;" ^
 "foreach($c in $m){$a=($a+$c)%%65521;$b=($b+$a)%%65521};" ^
 "foreach($v in $b,$a){$mem.WriteByte($v -shr 8);$mem.WriteByte($v -band 255)};" ^
 "$packed=$mem.ToArray();" ^
 "$mem.Dispose();" ^
 "return ,$packed;" ^
 "};" ^
 "$rth='ea0fbd23982f64636c6a592edd2ffe6dd24adf96c6c3e9c17175b6aec88f4033';" ^
 "$mode=$env:UHJ_MODE;" ^
 "$pre=$env:UHJ_STEP -eq 'pre';" ^
 "if($mode -eq '4'){exit 2};" ^
 "if($mode -notin '1','2','3'){throw 'Choose 1 to 4.'};" ^
 "if(![IO.File]::Exists($exe)){throw 'Place Install_EN.bat next to UnHolY JaiL.exe and close the game.'};" ^
 "$src=[IO.File]::ReadAllBytes($exe);" ^
 "$current=Digest $src;" ^
 "if($mode -eq '1'){" ^
 "$bin=[IO.Path]::Combine($root,'Patch\UI121.bin');" ^
 "if(![IO.File]::Exists($bin)){throw 'Missing Patch\UI121.bin. Extract the full ZIP.'};" ^
 "$en=[IO.File]::ReadAllBytes((Join-Path $root 'Patch\Text121.bin'));" ^
 "if((Digest $en) -ne 'bafdfa6ba4100aed4b64c40ca147436782097270a114d407764afcdba2ada777'){throw 'Damaged Text121.bin.'};" ^
 "$patch=[IO.File]::ReadAllBytes($bin);" ^
 "if((Digest $patch) -ne 'acf929ce79753605c256f2d515663f948e57819fb70947b12d3659459327ab81'){throw 'Damaged UI121.bin.'};" ^
 "};" ^
 "if($current -eq $orig){" ^
 "if($mode -ne '1'){Write-Host 'Original 1.21 already in place.';exit 2};" ^
 "if(!$pre){throw 'Setup did not finish.'};" ^
 "exit 0;" ^
 "};" ^
 "if(![IO.File]::Exists($receipt)){" ^
 "foreach($f in [IO.Directory]::GetFiles($root,'UnHolY JaiL.exe.before-*.bak')){" ^
 "$id=$f.Substring($exe.Length+8,$f.Length-$exe.Length-12);" ^
 "$pair=$exe+'.'+$id+'.sha256';" ^
 "if($id -match '^[a-z0-9]+$' -and [IO.File]::Exists($pair)){$bak=$f;$receipt=$pair;break}" ^
 "}" ^
 "};" ^
 "if(![IO.File]::Exists($receipt) -or ![IO.File]::Exists($bak)){throw 'Use the original Complete Edition 1.21 or keep the matching .bak and .sha256 files.'};" ^
 "$clean=[IO.File]::ReadAllBytes($bak);" ^
 "if((Digest $clean) -ne $orig){throw 'Original backup mismatch.'};" ^
 "$at=394720+[BitConverter]::ToInt32($src,394764);" ^
 "if($at -lt 1200000 -or $at -gt 1300000 -or ($src.Length-$at) -ne ($clean.Length-1214244) -or [Text.Encoding]::ASCII.GetString($src,$at,4) -ne 'PAMU'){throw 'Unexpected game layout.'};" ^
 "function Tail($v){$h=[Security.Cryptography.SHA256]::Create();try{return [BitConverter]::ToString($h.ComputeHash($v,$at,($v.Length-$at))).Replace('-','')}finally{$h.Dispose()}}" ^
 "$before='06aafce05e1236b5b6a19d053b65c1a30bb3ec547551c16e6b60c31065dcc4b7';" ^
 "$after='0416ee1555bbb9d2e43abd74a60331d686ab5faa51daae9ef41b25c626a17e05';" ^
 "$tail=Tail $src;" ^
 "if($tail -notin $before,$after,'7390b0a40da5fceb286e9ead64ba23c5bb1dab600ddbaa353b6fe76454cd93ca','098019c6e5ec0d8a1ffc21e95990c61aeedb2a238cc96c602275b57cb7385ff7','fc4cdad1c474740b405c1d16ed1d9cb3d9e8fc6838c0ca6426839064a453fced','0db0e4fba9cb893e520f10e1448478524baa58a37ea2a842a35bd5de921f2cc1'){throw 'Unknown build.'};" ^
 "$out=$src.Clone();" ^
 "[Array]::Copy($clean,1214244,$out,$at,($src.Length-$at));" ^
 "$n=Size $src 394808;" ^
 "if($n -lt 400000 -or $n -gt 490000){throw 'Runtime size mismatch.'};" ^
 "$modern=(Digest (UnpackIni $src 394812 $n)) -eq $rth;" ^
 "if($modern){" ^
 "$plain=[byte[]]::new(420811);" ^
 "[Array]::Copy($clean,394812,$plain,0,420811);" ^
 "$out=JoinGame $out $plain;" ^
 "$at+=420811-$n;" ^
 "};" ^
 "if((Digest $out) -ne [IO.File]::ReadAllText($receipt)){throw 'Patch receipt mismatch. Keep all backup files.'};" ^
 "if($mode -eq '1'){" ^
 "$ini=UnpackIni $out 1117734 (Size $out 1117730);" ^
 "$dest=[Text.Encoding]::Unicode.GetString($ini,17152,416).Split([char]0)[0];" ^
 "if($dest -ne $save){throw 'Folder changed. Select 3 first, then reinstall with 1.'};" ^
 "if($tail -eq $after -and $modern){Write-Host 'English Patch v1.0.0 is already installed.';exit 2};" ^
 "if($pre -and $tail -eq $before){exit 0};" ^
 "$stream=[IO.MemoryStream]::new($patch,$false);" ^
 "$r=[IO.BinaryReader]::new($stream);" ^
 "if([Text.Encoding]::ASCII.GetString($r.ReadBytes(8)) -ne 'JAILUI06' -or $r.ReadInt32() -ne 360){throw 'Invalid patch header.'};" ^
 "$end=0;" ^
 "for($i=0;$i -lt 360;$i++){" ^
 "$offset=$r.ReadInt32();" ^
 "$v=$r.ReadInt32();" ^
 "$length=[Math]::Abs($v);" ^
 "if($offset -le 5002142 -or $offset -lt $end -or $length -lt 1 -or $offset+$length -gt $src.Length-$at){throw 'Block out of range.'};" ^
 "$buf=$r.ReadBytes($length);" ^
 "if($v -lt 0){" ^
 "for($j=0;$j -lt $length;$j++){$buf[$j]=$buf[$j] -bxor $clean[1214244+$offset+$j]};" ^
 "};" ^
 "$buf.CopyTo($out,($at+$offset));" ^
 "$end=$offset+$length;" ^
 "};" ^
 "if($stream.Position -ne $patch.Length -or (Tail $out) -ne $after){throw 'UI verification failed.'};" ^
 "$r.Dispose();" ^
 "$m=[byte[]]::new((Size $en 8));" ^
 "(UnpackIni $clean 394812 420811).CopyTo($m,0);" ^
 "$k=16;" ^
 "while($k -lt $en.Length){" ^
 "$l=Size $en ($k+4);" ^
 "[Array]::Copy($en,($k+8),$m,(Size $en $k),$l);" ^
 "$k+=8+$l;" ^
 "};" ^
 "if((Digest $m) -ne $rth){throw 'Text verification failed.'};" ^
 "$out=JoinGame $out (ZipText $m);" ^
 "$at=394720+(Size $out 394764);" ^
 "if((Digest (UnpackIni $out 394812 (Size $out 394808))) -ne $rth -or (Tail $out) -ne $after){throw 'Check failed.'};" ^
 "$message='English Patch v1.0.0 installed. Start UnHolY JaiL.exe.';" ^
 "}else{" ^
 "if($mode -eq '3'){$out=$clean;$message='Original 1.21 restored.'}else{$message='Japanese text restored.'};" ^
 "};" ^
 "if((Digest $out) -ne $current){" ^
 "NewFile $tmp $out;" ^
 "if((Digest ([IO.File]::ReadAllBytes($tmp))) -ne (Digest $out) -or (Digest ([IO.File]::ReadAllBytes($exe))) -ne $current){throw 'Write failed or game changed.'};" ^
 "[IO.File]::Replace($tmp,$exe,($tmp+'.old'));" ^
 "if((Digest ([IO.File]::ReadAllBytes($exe))) -ne (Digest $out)){throw 'Output changed. Keep the backup.'};" ^
 "[IO.File]::Delete($tmp+'.old');" ^
 "};" ^
 "if($mode -eq '3'){[IO.File]::Delete($receipt)};" ^
 "Write-Host $message;" ^
 "exit 2;" ^
 "}catch{Write-Host $_.Exception.Message -ForegroundColor Red;exit 1}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}"
exit /b %errorlevel%

:prepare
powershell.exe -NoLogo -NoProfile -NonInteractive -Command ^
 "$ErrorActionPreference='Stop';" ^
 "$root=[IO.Directory]::GetCurrentDirectory();" ^
 "$exe=[IO.Path]::Combine($root,'UnHolY JaiL.exe');" ^
 "$save=[IO.Path]::Combine($root,'savedata.ini');" ^
 "$bak=$exe+'.before-en.bak';" ^
 "$receipt=$exe+'.en.sha256';" ^
 "$orig='1DBA44BE0FE2DB7B0B81D8805F804325682996B1E59B5CFB49AF1180A3308A07';" ^
 "$tmp=$exe+'.'+[guid]::NewGuid().ToString('N')+'.tmp';" ^
 "function Digest([byte[]]$b){$s=[Security.Cryptography.SHA256]::Create();try{return [BitConverter]::ToString($s.ComputeHash($b)).Replace('-','')}finally{$s.Dispose()}}" ^
 "function Put32($b,$p,[int]$x){[BitConverter]::GetBytes($x).CopyTo($b,$p)}" ^
 "function UnpackIni($b,$p,$n){$s=[IO.MemoryStream]::new($b,($p+2),($n-6),$false);$z=[IO.Compression.DeflateStream]::new($s,[IO.Compression.CompressionMode]::Decompress);$t=[IO.MemoryStream]::new();try{$z.CopyTo($t);return ,$t.ToArray()}finally{$z.Dispose();$s.Dispose();$t.Dispose()}}" ^
 "function NewFile($p,$b){$s=[IO.File]::Open($p,'CreateNew','Write','None');try{$s.Write($b,0,$b.Length);$s.Flush($true)}finally{$s.Dispose()}}" ^
 "try{" ^
 "$created=$false;" ^
 "if(![IO.File]::Exists($exe)){throw 'Place this BAT next to UnHolY JaiL.exe.'};" ^
 "$src=[IO.File]::ReadAllBytes($exe);" ^
 "$current=Digest $src;" ^
 "$hasBak=[IO.File]::Exists($bak);" ^
 "if($current -ne $orig){" ^
 "if([IO.File]::Exists($receipt) -and [IO.File]::ReadAllText($receipt) -eq $current){Write-Host 'Using existing installation.';exit 0};" ^
 "throw 'Only the unmodified Complete Edition 1.21 is supported.'};" ^
 "if($root.StartsWith('\\') -or $save.Length -gt 206){throw 'Move the game to a shorter writable folder.'};" ^
 "if([IO.File]::Exists($save)){" ^
 "$f=[IO.File]::Open($save,'Open','ReadWrite','None');$f.Dispose();" ^
 "};" ^
 "if($hasBak -and (Digest ([IO.File]::ReadAllBytes($bak))) -ne $orig){throw 'Existing backup differs. Keep it safe.'};" ^
 "$p=1117734;" ^
 "$n=5398;" ^
 "$m=UnpackIni $src $p $n;" ^
 "if((Digest $m) -ne '52CDD0D5265DBE45966A787D0082E01ADA41553C898F02347840ADED98D6332F'){throw 'Wrong Ini module.'};" ^
 "$path=[Text.Encoding]::Unicode.GetBytes($save+[char]0);" ^
 "$path.CopyTo($m,0x4300);" ^
 "Put32 $m 0x238 (0x300+$path.Length);" ^
 "foreach($i in 0x181e,0x185e){$m[$i]=0xb8;Put32 $m ($i+1) 0x10e04300;$m[$i+10]=0};" ^
 "[Array]::Copy($m,0x60d4,$m,0x60d8,0x98);" ^
 "Put32 $m 0x6004 0xd8;" ^
 "Put32 $m 0x18c 0x170;" ^
 "Put32 $m 0x288 0x212;" ^
 "$r=@(for($i=0x6008;$i -lt 0x60d2;$i+=2){[int][BitConverter]::ToUInt16($m,$i)})+@(0x381f,0x385f);" ^
 "$i=0x6008;" ^
 "foreach($v in ($r|Sort-Object)){[BitConverter]::GetBytes([uint16]$v).CopyTo($m,$i);$i+=2};" ^
 "$m[0x60d6]=0;" ^
 "$m[0x60d7]=0;" ^
 "$mem=[IO.MemoryStream]::new();" ^
 "$mem.WriteByte(120);" ^
 "$mem.WriteByte(156);" ^
 "$z=[IO.Compression.DeflateStream]::new($mem,[IO.Compression.CompressionLevel]::Optimal,$true);" ^
 "$z.Write($m,0,$m.Length);" ^
 "$z.Close();" ^
 "$a=1;" ^
 "$b=0;" ^
 "foreach($c in $m){$a=($a+$c)%%65521;$b=($b+$a)%%65521};" ^
 "foreach($v in $b,$a){$mem.WriteByte($v -shr 8);$mem.WriteByte($v -band 255)};" ^
 "$packed=$mem.ToArray();" ^
 "$mem.Dispose();" ^
 "$delta=$packed.Length-$n;" ^
 "$out=[byte[]]::new($src.Length+$delta);" ^
 "[Array]::Copy($src,$out,$p);" ^
 "$packed.CopyTo($out,$p);" ^
 "[Array]::Copy($src,($p+$n),$out,($p+$packed.Length),($src.Length-$p-$n));" ^
 "Put32 $out ($p-4) $packed.Length;" ^
 "Put32 $out 394764 (819524+$delta);" ^
 "if([Text.Encoding]::ASCII.GetString($out,(1214244+$delta),4) -ne 'PAMU' -or (Digest (UnpackIni $out $p $packed.Length)) -ne (Digest $m)){throw 'Patch validation failed.'};" ^
 "if(!$hasBak){NewFile $bak $src};" ^
 "if((Digest ([IO.File]::ReadAllBytes($bak))) -ne $orig){throw 'Backup failed.'};" ^
 "if([IO.File]::Exists($receipt)){throw 'A previous patch receipt exists. Keep it with its matching EXE.'};" ^
 "NewFile $receipt ([Text.Encoding]::ASCII.GetBytes((Digest $out)));" ^
 "$created=$true;" ^
 "NewFile $tmp $out;" ^
 "if((Digest ([IO.File]::ReadAllBytes($tmp))) -ne (Digest $out) -or (Digest ([IO.File]::ReadAllBytes($exe))) -ne $current){throw 'Write failed or game file changed.'};" ^
 "[IO.File]::Replace($tmp,$exe,($tmp+'.old'));" ^
 "$created=$false;" ^
 "if((Digest ([IO.File]::ReadAllBytes($exe))) -ne (Digest $out)){throw 'Output changed. Keep the backup.'};" ^
 "[IO.File]::Delete($tmp+'.old');" ^
 "}catch{Write-Host $_.Exception.Message -ForegroundColor Red;exit 1}finally{if($created){[IO.File]::Delete($receipt)};if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}"
exit /b %errorlevel%

:download
powershell.exe -NoLogo -NoProfile -NonInteractive -Command ^
 "if($env:UHJ_MODE -ne '1'){exit 0};" ^
 "$ErrorActionPreference='Stop';" ^
 "$root=[IO.Directory]::GetCurrentDirectory();" ^
 "$client=$null;" ^
 "$pending=@{};" ^
 "function FileHash($path){$s=[Security.Cryptography.SHA256]::Create();$f=[IO.File]::OpenRead($path);try{return [BitConverter]::ToString($s.ComputeHash($f)).Replace('-','')}finally{$f.Dispose();$s.Dispose()}};" ^
 "try{" ^
 "if(![IO.File]::Exists((Join-Path $root 'UnHolY JaiL.exe'))){throw 'Place the online installer next to UnHolY JaiL.exe.'};" ^
 "$base='https://raw.githubusercontent.com/DebaucheryArcher/UnHolY-JaiL-Complete-Edition-English-Patch/acad926c74d9bfdb751027fdc2bc9c4d2c2aa458/';" ^
 "$files=@{'Patch/UI121.bin'='acf929ce79753605c256f2d515663f948e57819fb70947b12d3659459327ab81';'Patch/Text121.bin'='bafdfa6ba4100aed4b64c40ca147436782097270a114d407764afcdba2ada777';'Guide_EN.html'='ceff8f880ac2a6cf709f8e89c6bc27181b83f1e4969d04a35296f87d72454631'};" ^
 "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;" ^
 "$client=New-Object Net.WebClient;" ^
 "$client.Headers.Add('User-Agent','UnHolY-JaiL-English-Patch/1.0.0');" ^
 "foreach($key in $files.Keys){" ^
 "$dst=Join-Path $root $key;" ^
 "if([IO.File]::Exists($dst) -and (FileHash $dst) -eq $files[$key]){continue};" ^
 "Write-Host ('  Downloading '+$key+'...');" ^
 "$temp=Join-Path $root ([guid]::NewGuid().ToString('N')+'.tmp');" ^
 "$pending[$dst]=$temp;" ^
 "$client.DownloadFile(($base+$key),$temp);" ^
 "if((FileHash $temp) -ne $files[$key]){throw ('Unexpected file content for '+$key)};" ^
 "};" ^
 "foreach($dst in $pending.Keys){" ^
 "[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dst));" ^
 "if([IO.File]::Exists($dst)){$prev=$pending[$dst]+'.old';[IO.File]::Replace($pending[$dst],$dst,$prev);[IO.File]::Delete($prev)}else{[IO.File]::Move($pending[$dst],$dst)};" ^
 "};" ^
 "Write-Host '  English patch files are ready.';" ^
 "exit 0;" ^
 "}catch{" ^
 "Write-Host $_.Exception.Message -ForegroundColor Red;" ^
 "Write-Host 'The game was not changed. Check your connection or use the offline ZIP.';" ^
 "Write-Host 'This installer needs public GitHub access for the initial download.';" ^
 "exit 2;" ^
 "}finally{" ^
 "if($client){$client.Dispose()};" ^
 "foreach($temp in $pending.Values){if([IO.File]::Exists($temp)){[IO.File]::Delete($temp)}};" ^
 "}"
exit /b %errorlevel%
