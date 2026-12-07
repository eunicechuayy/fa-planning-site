# Local preview server: serves ..\index.html at http://localhost:8765
$page = Join-Path $PSScriptRoot '..\index.html'
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://localhost:8765/')
$listener.Start()
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $bytes = [System.IO.File]::ReadAllBytes($page)
  $ctx.Response.ContentType = 'text/html; charset=utf-8'
  $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
  $ctx.Response.Close()
}
