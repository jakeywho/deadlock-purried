# writes a single file vpk (version 2) with all the data inside the _dir.vpk

$script:CrcTable = $null

function Get-Crc32([byte[]]$bytes) {
    if (-not $script:CrcTable) {
        $script:CrcTable = New-Object 'uint32[]' 256
        for ($i = 0; $i -lt 256; $i++) {
            [uint32]$c = $i
            for ($k = 0; $k -lt 8; $k++) {
                if ($c -band 1) { $c = ([uint32]3988292384 -bxor ($c -shr 1)) } else { $c = $c -shr 1 }
            }
            $script:CrcTable[$i] = $c
        }
    }
    [uint32]$crc = [uint32]::MaxValue
    foreach ($b in $bytes) {
        $crc = [uint32]($script:CrcTable[($crc -bxor $b) -band 0xFF] -bxor ($crc -shr 8))
    }
    return [uint32]($crc -bxor [uint32]::MaxValue)
}

function Write-Vpk {
    param(
        [string]$Root,
        [System.IO.FileInfo[]]$Files,
        [string]$Out
    )

    $enc = [System.Text.Encoding]::ASCII
    $rootFull = (Resolve-Path $Root).Path.TrimEnd('\') + '\'

    # group as extension -> folder -> files
    $tree = @{}
    foreach ($f in $Files) {
        $rel  = $f.FullName.Substring($rootFull.Length).Replace('\', '/').ToLower()
        $ext  = [System.IO.Path]::GetExtension($rel).TrimStart('.')
        $dir  = [System.IO.Path]::GetDirectoryName($rel)
        $dir  = if ($dir) { $dir.Replace('\', '/') } else { ' ' }
        $name = [System.IO.Path]::GetFileNameWithoutExtension($rel)
        if (-not $tree.ContainsKey($ext)) { $tree[$ext] = @{} }
        if (-not $tree[$ext].ContainsKey($dir)) { $tree[$ext][$dir] = New-Object System.Collections.ArrayList }
        [void]$tree[$ext][$dir].Add(@{ Name = $name; File = $f })
    }

    $treeMs = New-Object System.IO.MemoryStream
    $tw = New-Object System.IO.BinaryWriter($treeMs)
    $dataMs = New-Object System.IO.MemoryStream

    foreach ($ext in ($tree.Keys | Sort-Object)) {
        $tw.Write($enc.GetBytes($ext)); $tw.Write([byte]0)
        foreach ($dir in ($tree[$ext].Keys | Sort-Object)) {
            $tw.Write($enc.GetBytes($dir)); $tw.Write([byte]0)
            foreach ($e in ($tree[$ext][$dir] | Sort-Object { $_.Name })) {
                $bytes = [System.IO.File]::ReadAllBytes($e.File.FullName)
                $tw.Write($enc.GetBytes($e.Name)); $tw.Write([byte]0)
                $tw.Write([uint32](Get-Crc32 $bytes))
                $tw.Write([uint16]0)                  # preload bytes
                $tw.Write([uint16]0x7FFF)             # data is in this file
                $tw.Write([uint32]$dataMs.Position)   # offset
                $tw.Write([uint32]$bytes.Length)      # length
                $tw.Write([uint16]0xFFFF)             # terminator
                $dataMs.Write($bytes, 0, $bytes.Length)
            }
            $tw.Write([byte]0)
        }
        $tw.Write([byte]0)
    }
    $tw.Write([byte]0)
    $tw.Flush()

    $treeBytes = $treeMs.ToArray()
    $dataBytes = $dataMs.ToArray()
    $md5 = [System.Security.Cryptography.MD5]::Create()

    $headerMs = New-Object System.IO.MemoryStream
    $hw = New-Object System.IO.BinaryWriter($headerMs)
    $hw.Write([uint32]0x55AA1234)
    $hw.Write([uint32]2)
    $hw.Write([uint32]$treeBytes.Length)
    $hw.Write([uint32]$dataBytes.Length)
    $hw.Write([uint32]0)    # archive md5 section
    $hw.Write([uint32]48)   # other md5 section
    $hw.Write([uint32]0)    # signature section
    $hw.Flush()

    $treeMd5    = $md5.ComputeHash($treeBytes)
    $archiveMd5 = $md5.ComputeHash([byte[]]@())

    $body = New-Object System.IO.MemoryStream
    foreach ($part in $headerMs.ToArray(), $treeBytes, $dataBytes, $treeMd5, $archiveMd5) {
        $body.Write($part, 0, $part.Length)
    }
    $wholeMd5 = $md5.ComputeHash($body.ToArray())
    $body.Write($wholeMd5, 0, 16)

    [System.IO.File]::WriteAllBytes($Out, $body.ToArray())
}
