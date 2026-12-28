$root = (Get-Location).Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:8123/")
$listener.Start()
while ($true) {
  $context = $listener.GetContext()
  $request = $context.Request
  $response = $context.Response
  try {
    $relative = [System.Uri]::UnescapeDataString($request.Url.AbsolutePath)
    if ($relative -eq "/") { $relative = "/index.html" }
    $file = Join-Path $root ($relative.TrimStart("/"))
    if (Test-Path -LiteralPath $file -PathType Leaf) {
      $ext = [System.IO.Path]::GetExtension($file).ToLower()
      switch ($ext) {
        ".html" { $contentType = "text/html; charset=utf-8" }
        ".jpg" { $contentType = "image/jpeg" }
        ".jpeg" { $contentType = "image/jpeg" }
        ".png" { $contentType = "image/png" }
        ".webp" { $contentType = "image/webp" }
        ".svg" { $contentType = "image/svg+xml" }
        default { $contentType = "application/octet-stream" }
      }
      $bytes = [System.IO.File]::ReadAllBytes($file)
      $response.ContentType = $contentType
      $response.ContentLength64 = $bytes.Length
      $response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $response.StatusCode = 404
      $bytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
      $response.ContentType = "text/plain; charset=utf-8"
      $response.ContentLength64 = $bytes.Length
      $response.OutputStream.Write($bytes, 0, $bytes.Length)
    }
  } catch {
    try { $response.StatusCode = 500 } catch {}
  } finally {
    $response.Close()
  }
}
