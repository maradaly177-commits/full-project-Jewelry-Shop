try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    
    # Tìm file docx trong thư mục
    $docxFiles = Get-ChildItem -Path "d:\MvLdari-Jewelry-System\jewelry-frontend\" -Filter "*.docx"
    if ($docxFiles.Count -eq 0) {
        throw "Could not find any .docx file in jewelry-frontend"
    }
    $docxPath = $docxFiles[0].FullName
    $outputPath = "d:\MvLdari-Jewelry-System\jewelry-frontend\srs_content.txt"

    Write-Host "Opening DOCX from found path: $docxPath"
    $zip = [System.IO.Compression.ZipFile]::OpenRead($docxPath)
    $entry = $zip.GetEntry("word/document.xml")
    if ($null -eq $entry) {
        throw "Could not find word/document.xml in the DOCX file."
    }

    $stream = $entry.Open()
    $reader = New-Object System.IO.StreamReader($stream)
    $xmlText = $reader.ReadToEnd()
    $reader.Close()
    $stream.Close()
    $zip.Dispose()

    Write-Host "Parsing XML..."
    # Parse XML
    [xml]$xml = $xmlText
    $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
    $ns.AddNamespace("w", "http://schemas.openxmlformats.org/wordprocessingml/2006/main")
    
    $paragraphs = $xml.SelectNodes("//w:p", $ns)
    $lines = @()
    foreach ($p in $paragraphs) {
        $txtNodes = $p.SelectNodes(".//w:t", $ns)
        $pText = ""
        foreach ($t in $txtNodes) {
            $pText += $t.InnerText
        }
        if ($pText.Trim().Length -gt 0) {
            $lines += $pText
        }
    }

    $lines | Out-File -FilePath $outputPath -Encoding utf8
    Write-Host "Success! Extracted $($lines.Count) lines to $outputPath"
} catch {
    Write-Error $_
}
