# Splits the ROM zip into 300 MB parts for GitHub (the browser fails on one 1.3 GB file).
# Run in the folder with the zip:  powershell -ExecutionPolicy Bypass -File split-rom.ps1
$f = Get-ChildItem -Filter "CheipOS-J2Pro-*.zip" | Select-Object -First 1
if (-not $f) { Write-Host "No CheipOS-J2Pro-*.zip here"; exit 1 }
$size = 300MB
$buf = New-Object byte[] (4MB)
$in = [IO.File]::OpenRead($f.FullName)
$i = 1
while ($in.Position -lt $in.Length) {
    $name = "{0}.part{1:D2}" -f $f.Name, $i
    $out = [IO.File]::Create((Join-Path $f.DirectoryName $name))
    $w = 0
    while ($w -lt $size) {
        $n = $in.Read($buf, 0, [Math]::Min($buf.Length, $size - $w))
        if ($n -le 0) { break }
        $out.Write($buf, 0, $n); $w += $n
    }
    $out.Close()
    Write-Host ("{0}  {1} MB" -f $name, [Math]::Round($w / 1MB))
    $i++
}
$in.Close()
Write-Host "Done. Upload every .partNN file to the rom-base release."
