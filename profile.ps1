function draw {
    # === Set the file paths here ===
    $filePath1 = "ASCII ART PATH HERE" #C:\Users\art.txt
    $filePath2 = "DEVICE INFO PATH HERE" #C:\Users\device_info.txt

    # Read both files
    $art1 = Get-Content $filePath1 -Encoding utf8
    $art2 = Get-Content $filePath2 -Encoding utf8
    $gap = 3  # spaces between art and device info
	
    #Get storage info
    $drive = Get-PSDrive -Name C
    $c_total = [math]::Round(($drive.Used + $drive.Free) / 1GB, 2)
    $c_free_gb = [math]::Round($drive.Free / 1GB, 2)

    $drived = Get-PSDrive -Name D -ErrorAction SilentlyContinue
    if ($drived) {
        $d_total = [math]::Round(($drived.Used + $drived.Free) / 1GB, 2)
        $d_free_gb = [math]::Round($drived.Free / 1GB, 2)
	$d_notfound = 1
    }else{
	$d_free_gb = "test"
        $d_notfound = 0
    }

    # List of valid colors in PowerShell
    $validColors = [System.Enum]::GetNames([System.ConsoleColor])

    # Determine max number of lines
    $maxLines = [Math]::Max($art1.Count, $art2.Count)

    for ($i = 0; $i -lt $maxLines; $i++) {
        # Get lines (empty if index exceeds file length)
        $line1 = if ($i -lt $art1.Count) { $art1[$i] } else { "" }
        $line2 = if ($i -lt $art2.Count) { $art2[$i] } else { "" }

        # Function to print colored line
        $printColored = {
            param($line)
            
            #Code to dynamically change stuff in the art/device info
            if ($line -match "cstorage") {
             $line = $line -replace "cstorage", $c_free_gb
            }
            if ($line -match "ctotal") {
             $line = $line -replace "ctotal", $c_total
            }
            #D drive space 
            if( $d_notfound -eq 1 ) {
                if ($line -match "dstorage") {
                $line = $line -replace "dstorage", $d_free_gb
                }
                if ($line -match "dtotal") {
                $line = $line -replace "dtotal", $d_total
                }
            }else{
                if ($line -match "dstorage/dtotalGB") {
                $line = $line -replace "dstorage/dtotalGB", "Drive Not Found"
                }
            }

            $colormatches = [regex]::Matches($line, '\[(\w+)\](.*?)(?=\[\w+\]|$)')
            foreach ($m in $colormatches) {
                $colorName = $m.Groups[1].Value
                $text = $m.Groups[2].Value
                $color = if ($validColors -contains $colorName) { $colorName } else { 'White' }
                Write-Host $text -ForegroundColor $color -NoNewline
            }
        }

        # Print first line
        & $printColored $line1

        # Print gap
        Write-Host (" " * $gap) -NoNewline

        # Print second line
        & $printColored $line2

        # New line
        Write-Host ""
    }
}
