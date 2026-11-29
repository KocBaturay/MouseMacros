# Draws the MouseMacros icon at several sizes and packs them into app.ico (PNG-compressed frames).
Add-Type -AssemblyName System.Drawing
$sizes = 16, 20, 24, 32, 40, 48, 64, 128, 256
$outIco = Join-Path $PSScriptRoot "src\app.ico"
$outPng = Join-Path $PSScriptRoot "src\app-preview.png"

function RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}
function C([string]$hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }

$frames = @()
foreach ($s in $sizes) {
    $bmp = New-Object System.Drawing.Bitmap $s, $s, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.Clear([System.Drawing.Color]::Transparent)

    # Tile
    $tile = RoundRect 0 0 ($s - 0.5) ($s - 0.5) ($s * 0.22)
    $tb = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF 0, 0), (New-Object System.Drawing.PointF 0, $s), (C '#2B3130'), (C '#111413')
    $g.FillPath($tb, $tile)

    # Mouse body
    $bw = $s * 0.44; $bh = $s * 0.68; $bx = ($s - $bw) / 2; $by = $s * 0.16
    if ($s -ge 32) { $bx -= $s * 0.05 }   # leave room for the badge
    $body = RoundRect $bx $by $bw $bh ($bw / 2)
    $bb = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF 0, $by), (New-Object System.Drawing.PointF 0, ($by + $bh)), (C '#7CF08A'), (C '#18A34A')
    $g.FillPath($bb, $body)

    # Button split + wheel
    $dark = C '#0D1A11'
    $pw = [Math]::Max(1.0, $s * 0.035)
    $pen = New-Object System.Drawing.Pen $dark, $pw
    $cx = $bx + $bw / 2
    $g.DrawLine($pen, $cx, $by, $cx, $by + $bh * 0.36)
    $ww = [Math]::Max(1.5, $s * 0.085); $wh = $bh * 0.2
    $wheel = RoundRect ($cx - $ww / 2) ($by + $bh * 0.1) $ww $wh ($ww / 2)
    $g.FillPath((New-Object System.Drawing.SolidBrush $dark), $wheel)

    # Macro badge (lightning bolt) on larger sizes
    if ($s -ge 32) {
        $r = $s * 0.2; $ox = $s * 0.73; $oy = $s * 0.73
        $g.FillEllipse((New-Object System.Drawing.SolidBrush (C '#111413')), $ox - $r - $s * 0.04, $oy - $r - $s * 0.04, 2 * ($r + $s * 0.04), 2 * ($r + $s * 0.04))
        $g.FillEllipse((New-Object System.Drawing.SolidBrush (C '#F3F6F4')), $ox - $r, $oy - $r, 2 * $r, 2 * $r)
        $k = $r / 10
        $pts = @(
            (New-Object System.Drawing.PointF ($ox + 1.5 * $k), ($oy - 7 * $k)),
            (New-Object System.Drawing.PointF ($ox - 4.5 * $k), ($oy + 1 * $k)),
            (New-Object System.Drawing.PointF ($ox - 0.5 * $k), ($oy + 1 * $k)),
            (New-Object System.Drawing.PointF ($ox - 1.5 * $k), ($oy + 7 * $k)),
            (New-Object System.Drawing.PointF ($ox + 4.5 * $k), ($oy - 1 * $k)),
            (New-Object System.Drawing.PointF ($ox + 0.5 * $k), ($oy - 1 * $k))
        )
        $g.FillPolygon((New-Object System.Drawing.SolidBrush (C '#18A34A')), [System.Drawing.PointF[]]$pts)
    }
    $g.Dispose()
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    if ($s -eq 256) { $bmp.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png) }
    $bmp.Dispose()
    $frames += , @($s, $ms.ToArray())
}

# ICO container
$fs = [System.IO.File]::Create($outIco)
$w = New-Object System.IO.BinaryWriter $fs
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$frames.Count)
$offset = 6 + 16 * $frames.Count
foreach ($f in $frames) {
    $s = $f[0]; $data = $f[1]
    $b = if ($s -ge 256) { 0 } else { $s }
    $w.Write([byte]$b); $w.Write([byte]$b); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$data.Length); $w.Write([uint32]$offset)
    $offset += $data.Length
}
foreach ($f in $frames) { $w.Write([byte[]]$f[1]) }
$w.Close()
Write-Host "Wrote $outIco"
