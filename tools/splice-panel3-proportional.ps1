Add-Type -AssemblyName System.Drawing

$pagePath = "C:\Users\tracy\OneDrive\Desktop\S3 Maths\math-s3\dashboard\topics\coordinates\comics\01-distance-3-4-5.png"
$panelPath = "C:\Users\tracy\.cursor\projects\c-Users-tracy-OneDrive-Desktop-S3-Maths\assets\jm33-panel3-proportional-c.png"
$outputPath = "C:\Users\tracy\.cursor\projects\c-Users-tracy-OneDrive-Desktop-S3-Maths\assets\01-distance-proportional-final.png"
$previewPath = "C:\Users\tracy\.cursor\projects\c-Users-tracy-OneDrive-Desktop-S3-Maths\assets\panel3-proportional-final-preview.png"

function Open-Bitmap([string]$path) {
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $stream = New-Object System.IO.MemoryStream(,$bytes)
    $image = [System.Drawing.Image]::FromStream($stream)
    $bitmap = New-Object System.Drawing.Bitmap $image.Width, $image.Height
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.DrawImage($image, 0, 0, $image.Width, $image.Height)
    $graphics.Dispose()
    $image.Dispose()
    $stream.Dispose()
    return $bitmap
}

$page = Open-Bitmap $pagePath
$panel = Open-Bitmap $panelPath
$result = New-Object System.Drawing.Bitmap $page.Width, $page.Height
$graphics = [System.Drawing.Graphics]::FromImage($result)
$graphics.DrawImage($page, 0, 0)

# Fit the complete generated panel without cropping any top or bottom content.
# 904/1496 and 266/440 are both about 0.604, so there is no flattening.
# The narrow side margins use the panel's own paper colour.
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$paperColour = $panel.GetPixel(500, 300)
$paperBrush = New-Object System.Drawing.SolidBrush $paperColour
$graphics.FillRectangle($paperBrush, 4, 602, 1016, 266)
$paperBrush.Dispose()
$graphics.DrawImage(
    $panel,
    (New-Object System.Drawing.Rectangle 62, 602, 899, 266),
    (New-Object System.Drawing.Rectangle 25, 272, 1486, 440),
    [System.Drawing.GraphicsUnit]::Pixel
)
$graphics.Dispose()
$result.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)

$preview = New-Object System.Drawing.Bitmap 1024, 280
$previewGraphics = [System.Drawing.Graphics]::FromImage($preview)
$previewGraphics.DrawImage(
    $result,
    (New-Object System.Drawing.Rectangle 0, 0, 1024, 280),
    (New-Object System.Drawing.Rectangle 0, 590, 1024, 280),
    [System.Drawing.GraphicsUnit]::Pixel
)
$previewGraphics.Dispose()
$preview.Save($previewPath, [System.Drawing.Imaging.ImageFormat]::Png)

$preview.Dispose()
$result.Dispose()
$page.Dispose()
$panel.Dispose()

Write-Output "Created proportional panel 3 without scaling."
