Add-Type -AssemblyName System.Drawing

$size = 40
$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

# Background - transparent or dark
$g.Clear([System.Drawing.Color]::Transparent)

# Coffee cup color
$cupBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(210, 105, 30))
$cupPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(210, 105, 30), 2)
$steamPen = New-Object System.Drawing.Pen([System.Drawing.Color]::LightGray, 1)

# Cup body
$cupX = 8
$cupY = 14
$cupWidth = 20
$cupHeight = 18
$g.FillRectangle($cupBrush, $cupX, $cupY, $cupWidth, $cupHeight)

# Cup handle
$handleRect = New-Object System.Drawing.Rectangle(($cupX + $cupWidth - 2), ($cupY + 4), 8, 10)
$g.DrawArc($cupPen, $handleRect, -90, 180)

# Saucer
$g.FillEllipse($cupBrush, ($cupX - 4), ($cupY + $cupHeight - 2), ($cupWidth + 8), 6)

# Steam lines
$steamX1 = $cupX + 5
$steamX2 = $cupX + 10
$steamX3 = $cupX + 15
$steamY = $cupY - 2

# Wavy steam
$g.DrawLine($steamPen, $steamX1, $steamY, ($steamX1 - 2), ($steamY - 4))
$g.DrawLine($steamPen, ($steamX1 - 2), ($steamY - 4), ($steamX1 + 1), ($steamY - 8))

$g.DrawLine($steamPen, $steamX2, $steamY, ($steamX2 + 2), ($steamY - 4))
$g.DrawLine($steamPen, ($steamX2 + 2), ($steamY - 4), ($steamX2 - 1), ($steamY - 8))

$g.DrawLine($steamPen, $steamX3, $steamY, ($steamX3 - 1), ($steamY - 4))
$g.DrawLine($steamPen, ($steamX3 - 1), ($steamY - 4), ($steamX3 + 1), ($steamY - 8))

$g.Dispose()
$projectDir = (Get-Location).Path
$outputPath = Join-Path $projectDir "resources\drawables\launcher_icon.png"
$bmp.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Write-Host "Coffee cup icon created successfully"
