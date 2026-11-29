# Greeny - port builder (Switch ports with Greeny achievements)
# Started by "Crear port.bat". Needs Docker Desktop. Ports that need a game ROM use YOUR OWN copy:
# nothing from the game is downloaded or uploaded, the ROM only stays on your PC.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with the progress bar
Add-Type -AssemblyName System.Windows.Forms

$es = (Get-Culture).TwoLetterISOLanguageName -eq 'es'
function T($spanish, $english) { if ($es) { $spanish } else { $english } }

$Here   = Split-Path -Parent $MyInvocation.MyCommand.Path
$Work   = Join-Path $env:LOCALAPPDATA 'GreenyPortBuilder'
$Image  = 'devkitpro/devkita64:latest'
$PortsZip = 'https://github.com/JhondyDario/greeny-ports/archive/refs/heads/main.zip'

# Each port: upstream source at a fixed commit, the ROM it needs (if any) and its SHA-1 without header.
$Ports = @(
    @{ Key = 'zelda3'; Name = 'The Legend of Zelda: A Link to the Past (zelda3)'
       Repo = 'snesrev/zelda3'; Commit = '45a149d8b4bb8098f53d1009f76e76e7d8b79bbf'
       Rom = 'Zelda: A Link to the Past (USA)'; Ext = '*.sfc;*.smc'; Sha1 = '6d4f10a8b10e10dbe624cb23cf03b88bb8252973' },
    @{ Key = 'sm'; Name = 'Super Metroid (sm)'
       Repo = 'snesrev/sm'; Commit = '578f90b3cc49557bb70060ad033bb90b8cf8ac50'
       Rom = 'Super Metroid (Japan, USA)'; Ext = '*.sfc;*.smc'; Sha1 = 'da957f0d63d14cb441d215462904c4fa8519c613' },
    @{ Key = 'cavestory'; Name = 'Cave Story (NXEngine-evo)'
       Repo = 'nxengine/nxengine-evo'; Commit = 'decfe2406e5b640153d0b77d34fc2d5c486ea433'
       Rom = $null }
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
    Fail (T "Falta Docker Desktop.`n`nSe abrió su página: instálalo, ábrelo una vez y vuelve a abrir 'Crear port.bat'." `
            "Docker Desktop is missing.`n`nIts page was opened: install it, open it once and run 'Crear port.bat' again.")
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
    $dialog.Filter = "SNES ROM ($($Port.Ext))|$($Port.Ext)|" + (T 'Todos los archivos' 'All files') + ' (*.*)|*.*'
    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Fail (T 'No elegiste ninguna ROM.' 'No ROM was chosen.') }
    $rom = [System.IO.File]::ReadAllBytes($dialog.FileName)
    if ($rom.Length % 1024 -eq 512) {                                         # some dumps carry a 512-byte copier header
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
