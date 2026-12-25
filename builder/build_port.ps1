# Greeny - port builder (Switch ports with Greeny achievements)
# Started by "Build port.bat". Needs Docker Desktop. Ports that need a game ROM use YOUR OWN copy:
# nothing from the game is downloaded or uploaded, the ROM only stays on your PC.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with the progress bar
# Windows PowerShell 5.1 starts with old TLS versions that GitHub and the Greeny catalog refuse: TLS 1.2 from the start
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Windows.Forms

$es = (Get-Culture).TwoLetterISOLanguageName -eq 'es'
function T($spanish, $english) { if ($es) { $spanish } else { $english } }

$Here   = Split-Path -Parent $MyInvocation.MyCommand.Path
$Work   = Join-Path $env:LOCALAPPDATA 'GreenyPortBuilder'
$Image  = 'devkitpro/devkita64:latest'
$PortsZip = 'https://github.com/JhondyDario/greeny-ports/archive/refs/heads/main.zip'

# Each port: upstream source at a fixed commit, the ROM it needs (if any) and its SHA-1 without header.
$Ports = @(
    @{ Key = 'sm64'; Id = '0500000000000001'; Name = 'Super Mario 64 (sm64ex)'
       Repo = 'JhondyDario/greeny-sm64'; Commit = 'a5f6cd69f85c53ccc21f5031937b775b2442f097'
       Rom = 'Super Mario 64 (USA)'; Ext = '*.z64;*.n64;*.v64'; Sha1 = '9bef1128717f958171a4afac3ed78ee2bb4e86ce'; N64 = $true },
    @{ Key = 'zelda3'; Id = '0500000000000002'; Name = 'The Legend of Zelda: A Link to the Past (zelda3)'
       Repo = 'snesrev/zelda3'; Commit = '45a149d8b4bb8098f53d1009f76e76e7d8b79bbf'
       Rom = 'Zelda: A Link to the Past (USA)'; Ext = '*.sfc;*.smc'; Sha1 = '6d4f10a8b10e10dbe624cb23cf03b88bb8252973' },
    @{ Key = 'sm'; Id = '0500000000000003'; Name = 'Super Metroid (sm)'
       Repo = 'snesrev/sm'; Commit = '578f90b3cc49557bb70060ad033bb90b8cf8ac50'
       Rom = 'Super Metroid (Japan, USA)'; Ext = '*.sfc;*.smc'; Sha1 = 'da957f0d63d14cb441d215462904c4fa8519c613' },
    @{ Key = 'cavestory'; Name = 'Cave Story (NXEngine-evo)'
       Repo = 'nxengine/nxengine-evo'; Commit = 'decfe2406e5b640153d0b77d34fc2d5c486ea433'
       Rom = $null },
    @{ Key = 'megamanx'; Id = '0500000000000012'; Name = 'Mega Man X (MegaManX-NX)'
       Repo = 'Thorhax/MegaManX-NX'; Commit = '442fae640cecd9ee5a5a7adaab46245248c0f5da'
       Rom = 'Mega Man X (USA) (Rev 1)'; Ext = '*.sfc;*.smc'; Sha1 = 'c65216760ba99178100a10d98457cf11496c2097' },
    @{ Key = 'smw'; Id = '0500000000000016'; Name = 'Super Mario World (smw)'
       Repo = 'snesrev/smw'; Commit = '3697aa82d4ca2428f735bab57605112bc7f1a6e6'
       Rom = 'Super Mario World (USA)'; Ext = '*.sfc;*.smc'; Sha1 = '6b47bb75d16514b6a476aa0c73a683a2a4c18765' }
)

function Say($text, $color = 'Gray') { Write-Host $text -ForegroundColor $color }
function Fail($text) {
    Say ''
    Say $text 'Red'
    [System.Windows.Forms.MessageBox]::Show($text, 'Greeny', 'OK', 'Error') | Out-Null
    exit 1
}
function Download($url, $file) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    try { Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing }
    catch { Fail (T "No se pudo bajar $url. Revisa tu conexión a internet.`n`n$($_.Exception.Message)" "Could not download $url. Check your internet connection.`n`n$($_.Exception.Message)") }
}
# A zip from GitHub has one folder inside: move its contents to $dest
function Unzip-Into($zip, $dest) {
    $tmp = "$dest.tmp"
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    $inner = Get-ChildItem $tmp | Select-Object -First 1
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    Move-Item $inner.FullName $dest
    Remove-Item -Recurse -Force $tmp
    Remove-Item $zip
}

Say ''
Say '  Greeny - ports' 'Green'
Say (T '  Crea un port para Switch con logros de Greeny.' '  Builds a Switch port with Greeny achievements.')
Say ''
for ($i = 0; $i -lt $Ports.Count; $i++) { Say ("  {0}. {1}" -f ($i + 1), $Ports[$i].Name) 'White' }
Say ''
$pick = Read-Host (T '¿Cuál quieres crear? Escribe el número' 'Which one? Type its number')
$n = 0
if (-not [int]::TryParse($pick, [ref]$n) -or $n -lt 1 -or $n -gt $Ports.Count) { Fail (T 'Ese número no está en la lista.' 'That number is not on the list.') }
$Port = $Ports[$n - 1]

# ---------- 1. Docker ----------
Say (T '[1/5] Buscando Docker...' '[1/5] Looking for Docker...') 'Cyan'
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Start-Process 'https://www.docker.com/products/docker-desktop/'
    Fail (T "Falta Docker Desktop.`n`nSe abrió su página: instálalo, ábrelo una vez y vuelve a abrir 'Build port.bat'." `
            "Docker Desktop is missing.`n`nIts page was opened: install it, open it once and run 'Build port.bat' again.")
}
function Docker-Ready {
    # Windows PowerShell turns a native program's error output into exceptions under 'Stop'
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { & docker info *> $null; return ($LASTEXITCODE -eq 0) } catch { return $false } finally { $ErrorActionPreference = $old }
}
if (-not (Docker-Ready)) {
    $desktop = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'
    if (Test-Path $desktop) {
        Say (T '      Abriendo Docker Desktop (puede tardar un minuto)...' '      Starting Docker Desktop (this can take a minute)...')
        Start-Process $desktop
    }
    $waited = 0
    while (-not (Docker-Ready) -and $waited -lt 180) { Start-Sleep -Seconds 5; $waited += 5 }
    if (-not (Docker-Ready)) {
        Fail (T "Docker Desktop no está corriendo.`n`nÁbrelo, espera a que diga 'Engine running' y vuelve a intentarlo." `
                "Docker Desktop is not running.`n`nOpen it, wait until it says 'Engine running' and try again.")
    }
}
Say (T '      Docker listo.' '      Docker is ready.') 'Green'

# ---------- 2. ROM (only the ports that need one) ----------
New-Item -ItemType Directory -Force -Path $Work | Out-Null
$In  = Join-Path $Work 'in'
$Out = Join-Path $Work 'out'
foreach ($d in @($In, $Out)) { if (Test-Path $d) { Remove-Item -Recurse -Force $d }; New-Item -ItemType Directory -Force -Path $d | Out-Null }
if ($Port.Rom) {
    Say (T "[2/5] Elige tu ROM: $($Port.Rom)..." "[2/5] Pick your ROM: $($Port.Rom)...") 'Cyan'
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = $Port.Rom
    $kind = if ($Port.N64) { 'N64 ROM' } else { 'SNES ROM' }
    $dialog.Filter = "$kind ($($Port.Ext))|$($Port.Ext)|" + (T 'Todos los archivos' 'All files') + ' (*.*)|*.*'
    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Fail (T 'No elegiste ninguna ROM.' 'No ROM was chosen.') }
    $rom = [System.IO.File]::ReadAllBytes($dialog.FileName)
    if ($Port.N64) {
        # the same N64 ROM comes in three byte orders; the build needs .z64 (big endian): 80 37 12 40
        if ($rom.Length -lt 4 -or $rom.Length % 4 -ne 0) { Fail (T 'Ese archivo no parece una ROM de Nintendo 64.' "That file doesn't look like a Nintendo 64 ROM.") }
        $head = '{0:X2}{1:X2}{2:X2}{3:X2}' -f $rom[0], $rom[1], $rom[2], $rom[3]
        if ($head -eq '37804012') {        # .v64: every 2 bytes swapped
            for ($i = 0; $i -lt $rom.Length; $i += 2) { $t = $rom[$i]; $rom[$i] = $rom[$i + 1]; $rom[$i + 1] = $t }
        } elseif ($head -eq '40123780') {  # .n64: every 4 bytes reversed
            for ($i = 0; $i -lt $rom.Length; $i += 4) {
                $a = $rom[$i]; $b = $rom[$i + 1]
                $rom[$i] = $rom[$i + 3]; $rom[$i + 1] = $rom[$i + 2]; $rom[$i + 2] = $b; $rom[$i + 3] = $a
            }
        } elseif ($head -ne '80371240') { Fail (T 'Ese archivo no parece una ROM de Nintendo 64.' "That file doesn't look like a Nintendo 64 ROM.") }
    }
    if (-not $Port.N64 -and $rom.Length % 1024 -eq 512) {                      # some SNES dumps carry a 512-byte copier header
        $bare = New-Object byte[] ($rom.Length - 512)
        [Array]::Copy($rom, 512, $bare, 0, $bare.Length)
        $rom = $bare
    }
    $sha = [System.Security.Cryptography.SHA1]::Create()
    $hash = -join ($sha.ComputeHash($rom) | ForEach-Object { $_.ToString('x2') })
    if ($hash -ne $Port.Sha1) {
        Fail (T "Esa ROM no es $($Port.Rom) sin modificar.`n`nSHA-1 esperado: $($Port.Sha1)`nTu archivo:      $hash" `
                "That ROM is not an unmodified $($Port.Rom).`n`nExpected SHA-1: $($Port.Sha1)`nYour file:       $hash")
    }
    [System.IO.File]::WriteAllBytes((Join-Path $In 'rom.sfc'), $rom)
    $rom = $null
    Say (T '      ROM correcta.' '      ROM is correct.') 'Green'
} else {
    Say (T '[2/5] Este juego es gratuito (freeware): no hace falta ROM.' '[2/5] This game is freeware: no ROM needed.') 'Cyan'
}

# ---------- the game's cover from the Greeny catalog, as the homebrew menu icon (optional) ----------
function Get-Icon($id, $file) {
    try {
        $api = 'https://mlwzlirkjgpyyldbtoci.supabase.co'
        $key = 'sb_publishable_r4Y8LjTEzu7A2Z9ecr2hEw_Jr-OT8RC'   # public by design (the website uses it too)
        $row = Invoke-RestMethod -Uri "$api/rest/v1/games?select=cover_path&title_id=eq.$id" -Headers @{ apikey = $key } -UseBasicParsing
        if (-not $row -or -not $row[0].cover_path) { return }
        $tmp = Join-Path $Work 'cover.tmp'
        Invoke-WebRequest -Uri "$api/storage/v1/object/public/covers/$($row[0].cover_path)" -OutFile $tmp -UseBasicParsing
        Add-Type -AssemblyName System.Drawing
        $src = [System.Drawing.Image]::FromFile($tmp)
        $bmp = New-Object System.Drawing.Bitmap 256, 256
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($src, 0, 0, 256, 256)
        $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Jpeg)
        $g.Dispose(); $bmp.Dispose(); $src.Dispose()
        Remove-Item $tmp -ErrorAction SilentlyContinue
        Say (T '      Carátula del catálogo lista.' '      Catalog cover ready.') 'Green'
    } catch {   # without the cover the port keeps its default icon
        Say (T '      No se pudo bajar la carátula: el port usará su icono de siempre.' "      Couldn't get the cover: the port keeps its default icon.") 'Yellow'
    }
}
if ($Port.Id) { Get-Icon $Port.Id (Join-Path $In 'icon.jpg') }

# ---------- 3. Source code ----------
Say (T '[3/5] Bajando el código...' '[3/5] Downloading the source code...') 'Cyan'
$Greeny = Join-Path $Work 'greeny-ports'
$Src    = Join-Path $Work $Port.Key
Download $PortsZip (Join-Path $Work 'greeny-ports.zip')
Unzip-Into (Join-Path $Work 'greeny-ports.zip') $Greeny
Download "https://github.com/$($Port.Repo)/archive/$($Port.Commit).zip" (Join-Path $Work 'source.zip')
Unzip-Into (Join-Path $Work 'source.zip') $Src

# ---------- 4. Build ----------
Say (T '[4/5] Compilando: la primera vez baja ~1 GB de herramientas y tarda entre 10 y 20 minutos...' `
       '[4/5] Building: the first time it downloads ~1 GB of tools and takes 10 to 20 minutes...') 'Cyan'
$ErrorActionPreference = 'Continue'   # the build writes warnings to the error output: they are not failures
$log = & docker run --rm -v "${Src}:/src" -v "${Greeny}:/greeny" -v "${In}:/in" -v "${Out}:/out" $Image bash "/greeny/$($Port.Key)/build.sh" 2>&1 | Tee-Object -Variable all
$ErrorActionPreference = 'Stop'
Remove-Item -Force (Join-Path $In 'rom.sfc') -ErrorAction SilentlyContinue   # your ROM is not kept in the work folder
if (-not (($all | Out-String) -match 'GREENY_BUILD_OK')) {
    Fail (T "La compilación falló. Copia lo que sale arriba en la ventana y pásalo en el Discord de Greeny." `
            "The build failed. Copy what the window shows above and share it on the Greeny Discord.")
}

# ---------- 5. Done ----------
Say (T '[5/5] Listo.' '[5/5] Done.') 'Cyan'
$made = Get-ChildItem $Out | Select-Object -First 1
$dest = Join-Path $Here $made.Name
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Move-Item $made.FullName $dest
Say ''
Say (T "  Tu port: $dest" "  Your port: $dest") 'Green'
Say (T "  Copia la carpeta '$($made.Name)' entera a sdmc:/switch/ y abre el .nro manteniendo R al abrir un juego (no desde el Álbum)." `
       "  Copy the whole '$($made.Name)' folder to sdmc:/switch/ and open the .nro holding R while starting a game (not from the Album).")
Say (T '  Necesitas Greeny 1.0.3 o más nuevo en la consola.' '  You need Greeny 1.0.3 or newer on the console.')
Start-Process explorer.exe "`"$dest`""
