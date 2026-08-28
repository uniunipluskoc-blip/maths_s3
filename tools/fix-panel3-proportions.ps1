Add-Type -AssemblyName System.Drawing

$pagePath = "C:\Users\tracy\OneDrive\Desktop\S3 Maths\math-s3\dashboard\topics\coordinates\comics\01-distance-3-4-5.png"
$backupPath = "C:\Users\tracy\Desktop\JM33-BACKUP-KEEP-01-distance.png"
$generatedPath = "C:\Users\tracy\.cursor\projects\c-Users-tracy-OneDrive-Desktop-S3-Maths\assets\p3-redraw-a.png"
$assetDir = "C:\Users\tracy\.cursor\projects\c-Users-tracy-OneDrive-Desktop-S3-Maths\assets"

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

function Save-Preview([System.Drawing.Bitmap]$page, [string]$path) {
    $preview = New-Object System.Drawing.Bitmap 1024, 280
    $graphics = [System.Drawing.Graphics]::FromImage($preview)
    $graphics.DrawImage(
        $page,
        (New-Object System.Drawing.Rectangle 0, 0, 1024, 280),
        (New-Object System.Drawing.Rectangle 0, 590, 1024, 280),
        [System.Drawing.GraphicsUnit]::Pixel
    )
    $graphics.Dispose()
    $preview.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $preview.Dispose()
}

$current = Open-Bitmap $pagePath
$backup = Open-Bitmap $backupPath
$generated = Open-Bitmap $generatedPath

# Candidate 1: keep the approved graph through x=470, then restore the original,
# normally proportioned speech bubble and girl.
$candidate1 = New-Object System.Drawing.Bitmap $current.Width, $current.Height
$g1 = [System.Drawing.Graphics]::FromImage($candidate1)
$g1.DrawImage($current, 0, 0)
$g1.DrawImage(
    $backup,
    (New-Object System.Drawing.Rectangle 470, 602, 550, 266),
    (New-Object System.Drawing.Rectangle 470, 602, 550, 266),
    [System.Drawing.GraphicsUnit]::Pixel
)
$g1.Dispose()

# The original graph extended a few clipped letters into the join. Rebuild
# only that narrow blank/grid area from the surrounding paper texture.
$random = New-Object System.Random 33
foreach ($rect in @(
    (New-Object System.Drawing.Rectangle 458, 612, 72, 58),
    (New-Object System.Drawing.Rectangle 450, 680, 80, 96)
)) {
    for ($x = $rect.Left; $x -lt $rect.Right; $x++) {
        for ($y = $rect.Top; $y -lt $rect.Bottom; $y++) {
            $blend = ($x - 450) / 80.0
            $blend = [Math]::Max(0.0, [Math]::Min(1.0, $blend))
            $noise = $random.Next(-2, 3)
            $red = [int][Math]::Round(244 + 2 * $blend) + $noise
            $green = [int][Math]::Round(242 + 3 * $blend) + $noise
            $blue = [int][Math]::Round(239 + 3 * $blend) + $noise
            $candidate1.SetPixel(
                $x,
                $y,
                [System.Drawing.Color]::FromArgb(
                    [Math]::Max(0, [Math]::Min(255, $red)),
                    [Math]::Max(0, [Math]::Min(255, $green)),
                    [Math]::Max(0, [Math]::Min(255, $blue))
                )
            )
        }
    }
}

$gridGraphics = [System.Drawing.Graphics]::FromImage($candidate1)
$gridPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(218, 218, 216)), 1
$gridGraphics.DrawLine($gridPen, 487, 612, 487, 776)
foreach ($gridY in @(688, 727, 767)) {
    $gridGraphics.DrawLine($gridPen, 450, $gridY, 530, $gridY)
}
$gridPen.Dispose()
$gridGraphics.Dispose()

$candidate1.Save("$assetDir\p3-proportion-original-right.png", [System.Drawing.Imaging.ImageFormat]::Png)
Save-Preview $candidate1 "$assetDir\p3-proportion-original-right-preview.png"

# Candidate 2: keep the approved graph through x=560. Replace only the right side
# with a naturally scaled crop from the unsquashed generated panel.
$candidate2 = New-Object System.Drawing.Bitmap $current.Width, $current.Height
$g2 = [System.Drawing.Graphics]::FromImage($candidate2)
$g2.DrawImage($current, 0, 0)
$g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g2.DrawImage(
    $generated,
    (New-Object System.Drawing.Rectangle 560, 602, 460, 266),
    (New-Object System.Drawing.Rectangle 700, 0, 836, 484),
    [System.Drawing.GraphicsUnit]::Pixel
)
$g2.Dispose()
$candidate2.Save("$assetDir\p3-proportion-generated-right.png", [System.Drawing.Imaging.ImageFormat]::Png)
Save-Preview $candidate2 "$assetDir\p3-proportion-generated-right-preview.png"

$candidate1.Dispose()
$candidate2.Dispose()
$current.Dispose()
$backup.Dispose()
$generated.Dispose()

Write-Output "Created two panel-3 proportion candidates."
