# Claude independent DSD VP12 Lean replay on the author's PC runner.
# Runs inside one Windows PowerShell 5.1 process started with -ExecutionPolicy Bypass (process scope only).
# Uses a temporary subst drive for short paths (removed at the end). Everything stays in the job workspace.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ws = $env:GITHUB_WORKSPACE
$root = Join-Path $ws '_w'
New-Item -ItemType Directory -Force $root | Out-Null
$drive = $null
foreach ($l in 'R','S','T','U','V','W','Y','Z') { if (-not (Test-Path "${l}:\")) { $drive = "${l}:"; break } }
if (-not $drive) { throw 'no free drive letter for subst' }
cmd /c "subst $drive `"$root`""
if ($LASTEXITCODE -ne 0) { throw 'subst failed' }
Write-Host "work drive $drive -> $root"
$fail = 0
try {
  $w = "$drive\"
  $env:MATHLIB_CACHE_DIR = "${drive}\mc"
  $env:XDG_CACHE_HOME = "${drive}\xc"
  New-Item -ItemType Directory -Force "${drive}\home" | Out-Null
  $env:HOME = "${drive}\home"
  $env:USERPROFILE_ORIG = $env:USERPROFILE
  $env:GIT_TERMINAL_PROMPT = '0'
  # process-scoped git config (no global/system change)
  $env:GIT_CONFIG_COUNT = '3'
  $env:GIT_CONFIG_KEY_0 = 'core.longpaths'; $env:GIT_CONFIG_VALUE_0 = 'true'
  $env:GIT_CONFIG_KEY_1 = 'core.autocrlf'; $env:GIT_CONFIG_VALUE_1 = 'false'
  $env:GIT_CONFIG_KEY_2 = 'safe.directory'; $env:GIT_CONFIG_VALUE_2 = '*'
  $dsdCommit = '5a5a453318d202b60bd8453f787bd99f56a4dc92'
  Get-CimInstance Win32_ComputerSystem | Select-Object Name, TotalPhysicalMemory | Format-List | Out-String | Write-Host
  # Lean release
  $zip = "${drive}\lean.zip"
  Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/leanprover/lean4/releases/download/v4.19.0/lean-4.19.0-windows.zip' -OutFile $zip
  New-Item -ItemType Directory -Force "${drive}\lean" | Out-Null
  cmd /c "tar -xf $zip -C ${drive}\lean"
  if ($LASTEXITCODE -ne 0) { Expand-Archive $zip -DestinationPath "${drive}\lean" }
  $bin = (Get-ChildItem -Recurse "${drive}\lean" -Filter lean.exe | Select-Object -First 1).DirectoryName
  $env:PATH = "$bin;$env:PATH"
  cmd /c "lean --version"
  # pinned DSD lake project
  git -c core.longpaths=true clone -q --filter=blob:none --no-checkout https://github.com/dominicus9708/DSD_Method_Family.git "${drive}\dsd"
  if ($LASTEXITCODE -ne 0) { throw 'clone failed' }
  Push-Location "${drive}\dsd"
  git -c core.longpaths=true sparse-checkout set DSD_Audit/audits/formal_proof/lean_verification
  git -c core.longpaths=true checkout -q $dsdCommit
  if ($LASTEXITCODE -ne 0) { throw 'checkout failed' }
  Pop-Location
  # copy the lake project out of the git worktree (avoid nested-repo effects)
  $proj = "${drive}\proj"
  Copy-Item -Recurse "${drive}\dsd\DSD_Audit\audits\formal_proof\lean_verification" $proj
  Push-Location $proj
  Write-Host ('lake-manifest ' + (Get-FileHash lake-manifest.json -Algorithm SHA256).Hash.ToLower())
  # pre-fetch every manifest package at its exact pinned rev (lake's own clone exits 128 on this PC)
  $man = Get-Content lake-manifest.json -Raw | ConvertFrom-Json
  foreach ($p in $man.packages) {
    $d = Join-Path $proj (".lake\packages\" + $p.name)
    New-Item -ItemType Directory -Force $d | Out-Null
    Push-Location $d
    cmd /c "git init -q && git remote add origin $($p.url) && git fetch -q --depth 1 origin $($p.rev) && git checkout -q FETCH_HEAD 2>&1"
    if ($p.name -eq 'proofwidgets') { cmd /c "git fetch -q --depth 1 --tags origin 2>&1"; Write-Host ("PWTAG " + ((git tag --points-at HEAD) -join ',')) }
    $head = (git rev-parse HEAD).Trim()
    Pop-Location
    Write-Host ("PKG {0} {1} {2}" -f $p.name, $head, ($(if ($head -eq $p.rev) {'OK'} else {'MISMATCH'})))
    if ($head -ne $p.rev) { throw "package rev mismatch $($p.name)" }
  }
  cmd /c "lake -v exe cache get > ${drive}\cacheget.log 2>&1"
  $cg = $LASTEXITCODE
  Get-Content "${drive}\cacheget.log" | Select-String -Pattern 'proofwidgets|ProofWidgets|curl|tar|release|error|Error' | Select-Object -Last 60 | ForEach-Object { Write-Host "CG $_" }
  $all = Get-Content "${drive}\cacheget.log"
  $k = 0; for ($j = 0; $j -lt $all.Count; $j++) { if ($all[$j] -match 'Running proofwidgets:release') { $k = $j } }
  if ($k -gt 0) { $all[[Math]::Max(0,$k-25)..([Math]::Min($all.Count-1,$k+25))] | Where-Object { $_ -notmatch '^\s*[0-9]+ +[0-9.]+[kMG]? ' } | ForEach-Object { Write-Host "CGT $_" } }
  if ($cg -ne 0) {
    Write-Host 'DIAG: proofwidgets release verbose'
    cmd /c "lake build proofwidgets:release -v > ${drive}\pw.log 2>&1"
    Get-Content "${drive}\pw.log" | Where-Object { $_ -notmatch '^\s*[0-9]+ +[0-9.]+[kMG]? ' -and $_ -notmatch 'LEAN_PATH=' } | Select-Object -Last 40 | ForEach-Object { Write-Host "PW $_" }
    cmd /c "where curl tar 2>&1"
    throw 'cache get failed'
  }
  $lp = ((& lake env cmd /c "echo %LEAN_PATH%") -join '').Trim()
  Write-Host "lake LEAN_PATH: $lp"
  Pop-Location
  # sources
  $src = "${drive}\src"
  Copy-Item -Recurse (Join-Path $ws 'dsd_pc_replay\src') $src
  Push-Location $src
  $bad = 0
  foreach ($line in Get-Content (Join-Path $ws 'dsd_pc_replay\SOURCES.sha256')) {
    $parts = $line -split '\s+', 2
    $a = (Get-FileHash $parts[1] -Algorithm SHA256).Hash.ToLower()
    if ($a -ne $parts[0]) { Write-Host "MISMATCH $($parts[1])"; $bad++ }
  }
  Write-Host "source mismatches: $bad"
  if ($bad -ne 0) { throw 'source hash mismatch' }
  # build the search path explicitly (lake env echo returned nothing under cmd quoting)
  $paths = @()
  foreach ($p in $man.packages) { $paths += (Join-Path $proj (".lake\packages\" + $p.name + "\.lake\build\lib\lean")) }
  $paths += (Join-Path $proj '.lake\build\lib\lean')
  $paths | ForEach-Object { Write-Host ("PATHENTRY {0} exists={1}" -f $_, (Test-Path $_)) }
  $env:LEAN_PATH = (@($src) + $paths) -join ';'
  Write-Host "LEAN_PATH entries: $((@($src) + $paths).Count)"
  New-Item -ItemType Directory -Force logs | Out-Null
  $mods = @('VP12Bounded','VP12Nodes','VP12Diagram','VP12Witness333','VP12Bridge','VP12FiniteRules','VP12FamilyBridge')
  foreach ($i in '11','13','00','02','01','03','04','05','07','09','14','16','20','21','06','10','12','15','17','18','19','08') { $mods += "VP12Clause$i" }
  $mods += @('VP12AllClauses','VP12SemanticSentence')
  foreach ($m in $mods) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    cmd /c "lean -DwarningAsError=true -o $m.olean $m.lean > logs\$m.log 2>&1"
    $rc = $LASTEXITCODE
    $sw.Stop()
    $h = (Get-FileHash "logs\$m.log" -Algorithm SHA256).Hash.ToLower()
    Write-Host ('RESULT {0} exit={1} secs={2:N0} logsha={3}' -f $m, $rc, $sw.Elapsed.TotalSeconds, $h)
    if ($rc -ne 0) { $fail = 1; Get-Content "logs\$m.log" -TotalCount 40 | ForEach-Object { Write-Host "ERR $m | $_" } }
  }
  $sb = New-Object System.Text.StringBuilder
  foreach ($m in $mods) { [void]$sb.Append([IO.File]::ReadAllText((Join-Path $src "logs\$m.log"))) }
  $enc = New-Object System.Text.UTF8Encoding($false)
  [IO.File]::WriteAllText((Join-Path $src 'DEPENDENCIES.txt'), $sb.ToString(), $enc)
  Write-Host ('CONCAT_SHA256 ' + (Get-FileHash (Join-Path $src 'DEPENDENCIES.txt') -Algorithm SHA256).Hash.ToLower())
  Write-Host '----- BEGIN DEPENDENCIES -----'
  foreach ($l in [IO.File]::ReadAllLines((Join-Path $src 'DEPENDENCIES.txt'))) { Write-Host "DEP $l" }
  Write-Host '----- END DEPENDENCIES -----'
  Pop-Location
} catch {
  Write-Host "FAILED: $_"
  $fail = 1
} finally {
  Set-Location $ws
  foreach ($d in 'dsd','proj','src','lean','mc','xc','home','clonetest') { if (Test-Path "${drive}\$d") { cmd /c "rmdir /s /q ${drive}\$d" } }
  cmd /c "subst $drive /d"
  cmd /c "rmdir /s /q `"$root`""
  Write-Host 'cleanup done'
}
exit $fail
