<# :
@echo off
if "%~1"=="" (start "" /max conhost.exe cmd.exe /c call "%~f0" big& exit /b)
title kenzokayy decoder
set "SELF=%~f0"
powershell -NoProfile -Command "Invoke-Expression ((Get-Content -Encoding UTF8 -LiteralPath $env:SELF) -join [Environment]::NewLine)"
if errorlevel 1 pause
exit /b
#>

$Host.UI.RawUI.BackgroundColor = 'Black'
$Host.UI.RawUI.ForegroundColor = 'Green'
Clear-Host
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
$version = 1   # put this up by one each time you change the script
function Show-Banner {
Clear-Host
$script:screen = New-Object 'System.Collections.Generic.List[string]'
Show-Centred (@'
  ____ _       _             __  __
 / ___(_)_ __ | |__   ___ _ _\ \/ /
| |   | | '_ \| '_ \ / _ \ '__\  /
| |___| | |_) | | | |  __/ |  /  \
 \____|_| .__/|_| |_|\___|_| /_/\_\
        |_|
'@ -split "`r?`n")
$discord = (' ' * ([Math]::Max(0, [int][Math]::Floor(([Console]::WindowWidth - 38) / 2)) + 38)) + 'Discord @trades24s'
$tag = (' ' * [Math]::Max(0, [int][Math]::Floor(([Console]::WindowWidth - 10) / 2))) + "VERSION $version"
foreach ($line in '', $discord, $tag, '') { Write-Host $line; $script:screen.Add($line) }
}
Clear-Host
# Make the text about 12% bigger, then maximise the window again
try {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class BigText {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct FontInfo {
        public int Size; public int Index; public short Width; public short Height;
        public int Family; public int Weight;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Name;
    }
    [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int n);
    [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern bool GetCurrentConsoleFontEx(IntPtr h, bool max, ref FontInfo f);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern bool SetCurrentConsoleFontEx(IntPtr h, bool max, ref FontInfo f);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
    public static void Grow() {
        IntPtr h = GetStdHandle(-11);
        FontInfo f = new FontInfo();
        f.Size = Marshal.SizeOf(typeof(FontInfo));
        if (!GetCurrentConsoleFontEx(h, false, ref f)) return;
        int height = f.Height > 0 ? f.Height : 16;
        f.Height = (short)(height * 9 / 8);
        f.Width = 0;
        f.Name = "Consolas";
        f.Family = 54;
        SetCurrentConsoleFontEx(h, false, ref f);
        ShowWindow(GetConsoleWindow(), 9);
        ShowWindow(GetConsoleWindow(), 3);
    }
}
"@
    [BigText]::Grow()
    Start-Sleep -Milliseconds 200
} catch { }
function Show-Centred($lines) {
    $w = ($lines | Measure-Object -Property Length -Maximum).Maximum
    $pad = ' ' * [Math]::Max(0, [int][Math]::Floor(([Console]::WindowWidth - $w) / 2))
    foreach ($l in $lines) { Write-Host ($pad + $l); if ($null -ne $script:screen) { $script:screen.Add($pad + $l) } }
}
# Just for show: code falling like a waterfall for 3.5 seconds
$w = [Console]::WindowWidth - 1
$h = [Console]::WindowHeight - 1
$chars = '01ABCDEF<>[]{}#$%&*+=/'
$left = New-Object int[] $w
$rows = New-Object 'System.Collections.Generic.List[string]'
1..$h | ForEach-Object { $rows.Add(' ' * $w) }
Clear-Host
$until = (Get-Date).AddMilliseconds(3500)
while ((Get-Date) -lt $until) {
    $row = New-Object char[] $w
    for ($x = 0; $x -lt $w; $x++) {
        if ($left[$x] -le 0 -and (Get-Random -Maximum 11) -eq 0) { $left[$x] = Get-Random -Minimum 4 -Maximum 18 }
        if ($left[$x] -gt 0 ) { $row[$x] = $chars[(Get-Random -Maximum $chars.Length)]; $left[$x]-- }
        else { $row[$x] = ' ' }
    }
    $rows.Insert(0, (-join $row))
    $rows.RemoveAt($h)
    [Console]::SetCursorPosition(0, [Console]::WindowTop)
    [Console]::Write($rows -join [Environment]::NewLine)
    Start-Sleep -Milliseconds 20
}
# password screen: a bar counts down while you type. Only a fingerprint of the password is stored here.
function Test-Password {
    $seconds = 15
    $want = '46ED87BC33C01880FE67CEBDF34C1C7EA71C6413AF7F7EA02121993DAE4906D8'
    $sha = [Security.Cryptography.SHA256]::Create()
    $wide = [Console]::WindowWidth - 1
    $mid = [Math]::Max(0, [int]([Console]::WindowHeight / 2) - 3)
    function Line($y, $text) {
        $pad = ' ' * [Math]::Max(0, [int](($wide - $text.Length) / 2))
        [Console]::SetCursorPosition(0, [Console]::WindowTop + $y)
        [Console]::Write(($pad + $text).PadRight($wide))
    }
    Clear-Host
    while ([Console]::KeyAvailable) { $null = [Console]::ReadKey($true) }  # forget keys pressed during the intro
    $typed = ''
    $until = (Get-Date).AddSeconds($seconds)
    while ($true) {
        $left = ($until - (Get-Date)).TotalSeconds
        if ($left -le 0) { return $false }
        $full = [int][Math]::Ceiling(40 * $left / $seconds)
        Line $mid 'E N T E R   P A S S W O R D'
        Line ($mid + 2) ('> ' + ('*' * [Math]::Min(30, $typed.Length)) + '_')
        Line ($mid + 4) ('[' + ('#' * $full) + ('-' * (40 - $full)) + ']')
        Line ($mid + 6) "$([int][Math]::Ceiling($left)) seconds left"
        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Enter') {
                $got = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($typed))).Replace('-', '')
                return ($got -eq $want)
            }
            elseif ($k.Key -eq 'Backspace') { if ($typed) { $typed = $typed.Substring(0, $typed.Length - 1) } }
            elseif ($k.KeyChar -ge ' ' -and $typed.Length -lt 64) { $typed += $k.KeyChar }
        }
        Start-Sleep -Milliseconds 50
    }
}
$allowed = Test-Password
$big = @'
   ###     ######   ######  ########  ######   ######
  ## ##   ##    ## ##    ## ##       ##    ## ##    ##
 ##   ##  ##       ##       ##       ##       ##
##     ## ##       ##       ######    ######   ######
######### ##       ##       ##             ##       ##
##     ## ##    ## ##    ## ##       ##    ## ##    ##
##     ##  ######   ######  ########  ######   ######

 ######   ########     ###    ##    ## ######## ######## ########
##    ##  ##     ##   ## ##   ###   ##    ##    ##       ##     ##
##        ##     ##  ##   ##  ####  ##    ##    ##       ##     ##
##   #### ########  ##     ## ## ## ##    ##    ######   ##     ##
##    ##  ##   ##   ######### ##  ####    ##    ##       ##     ##
##    ##  ##    ##  ##     ## ##   ###    ##    ##       ##     ##
 ######   ##     ## ##     ## ##    ##    ##    ######## ########
'@ -split "`r?`n"
if (-not $allowed) {
$big = @'
   ###     ######   ######  ########  ######   ######
  ## ##   ##    ## ##    ## ##       ##    ## ##    ##
 ##   ##  ##       ##       ##       ##       ##
##     ## ##       ##       ######    ######   ######
######### ##       ##       ##             ##       ##
##     ## ##    ## ##    ## ##       ##    ## ##    ##
##     ##  ######   ######  ########  ######   ######

########  ######## ##    ## #### ######## ########
##     ## ##       ###   ##  ##  ##       ##     ##
##     ## ##       ####  ##  ##  ##       ##     ##
##     ## ######   ## ## ##  ##  ######   ##     ##
##     ## ##       ##  ####  ##  ##       ##     ##
##     ## ##       ##   ###  ##  ##       ##     ##
########  ######## ##    ## #### ######## ########
'@ -split "`r?`n"
}
# build the big letters out of code characters (chunky ones, so the words stay readable)
$solid = '01ABCDEF#$%&'
$big = @($big | ForEach-Object { -join ($_.ToCharArray() | ForEach-Object { if ($_ -eq '#') { $solid[(Get-Random -Maximum $solid.Length)] } else { ' ' } }) })
# morph: the falling code turns into the big words, a few characters at a time
$grid = ($rows -join '').ToCharArray()
$goal = (' ' * $grid.Length).ToCharArray()
$top = [Math]::Max(0, [int](($h - $big.Count) / 2))
$indent = [Math]::Max(0, [int](($w - ($big | Measure-Object -Property Length -Maximum).Maximum) / 2))
for ($y = 0; $y -lt $big.Count -and ($top + $y) -lt $h; $y++) {
    for ($x = 0; $x -lt $big[$y].Length -and ($indent + $x) -lt $w; $x++) {
        $goal[($top + $y) * $w + $indent + $x] = $big[$y][$x]
    }
}
$order = @(0..($grid.Length - 1) | Get-Random -Count $grid.Length)
$chunk = [int][Math]::Ceiling($grid.Length / 30)
for ($i = 0; $i -lt $order.Count; $i += $chunk) {
    for ($j = $i; $j -lt $i + $chunk -and $j -lt $order.Count; $j++) { $grid[$order[$j]] = $goal[$order[$j]] }
    $frame = for ($y = 0; $y -lt $h; $y++) { New-Object string ($grid, ($y * $w), $w) }
    [Console]::SetCursorPosition(0, [Console]::WindowTop)
    [Console]::Write($frame -join [Environment]::NewLine)
    Start-Sleep -Milliseconds 30
}
# flash four times, just under three per second. Each frame is drawn in one go so the rhythm stays even.
$on = $frame -join [Environment]::NewLine
$off = @(1..$h | ForEach-Object { ' ' * $w }) -join [Environment]::NewLine
Start-Sleep -Milliseconds 200
foreach ($n in 1..4) {
    [Console]::SetCursorPosition(0, [Console]::WindowTop)
    [Console]::Write($off)
    Start-Sleep -Milliseconds 140
    [Console]::SetCursorPosition(0, [Console]::WindowTop)
    [Console]::Write($on)
    Start-Sleep -Milliseconds 200
}
Clear-Host
Start-Sleep -Milliseconds 140
if (-not $allowed) { exit 0 }

function Get-Random-Bytes($n) {
    $b = New-Object byte[] $n
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
    return ,$b
}
function Read-Exact($s, $n) {
    $b = New-Object byte[] $n
    $got = 0
    while ($got -lt $n) {
        $r = $s.Read($b, $got, $n - $got)
        if ($r -le 0) { throw "The other side disconnected." }
        $got += $r
    }
    return ,$b
}
function Get-Tag($key, $dir, $seq, $data) {
    $h = New-Object Security.Cryptography.HMACSHA256 (,$key)
    [byte[]]$all = @([byte]$dir) + [BitConverter]::GetBytes([long]$seq) + $data
    return ,$h.ComputeHash($all)
}
function Send-Secure($c, $text) {
    $aes = [Security.Cryptography.Aes]::Create()
    $aes.Key = $c.Enc
    $aes.IV = Get-Random-Bytes 16
    $p = [Text.Encoding]::UTF8.GetBytes($text)
    [byte[]]$body = $aes.IV + $aes.CreateEncryptor().TransformFinalBlock($p, 0, $p.Length)
    [byte[]]$packet = $body + (Get-Tag $c.Mac $c.Me $c.Out $body)
    $c.Out++
    [byte[]]$frame = [BitConverter]::GetBytes([int]$packet.Length) + $packet
    $c.Stream.Write($frame, 0, $frame.Length)
}
function Receive-Secure($c) {
    $len = [BitConverter]::ToInt32((Read-Exact $c.Stream 4), 0)
    if ($len -lt 64 -or $len -gt 8192) { throw "Bad data received." }
    $packet = Read-Exact $c.Stream $len
    [byte[]]$body = $packet[0..($len - 33)]
    [byte[]]$tag = $packet[($len - 32)..($len - 1)]
    $good = Get-Tag $c.Mac $c.Them $c.In $body
    if ([Convert]::ToBase64String($tag) -ne [Convert]::ToBase64String($good)) { throw "Wrong secret code, or the message was tampered with." }
    $c.In++
    $aes = [Security.Cryptography.Aes]::Create()
    $aes.Key = $c.Enc
    $aes.IV = [byte[]]$body[0..15]
    $p = $aes.CreateDecryptor().TransformFinalBlock($body, 16, $body.Length - 16)
    return [Text.Encoding]::UTF8.GetString($p)
}
function Wait-OrCancel($ms) {
    $until = (Get-Date).AddMilliseconds($ms)
    do {
        while ([Console]::KeyAvailable) { if ([Console]::ReadKey($true).Key -eq 'Escape') { return $true } }
        Start-Sleep -Milliseconds 100
    } while ((Get-Date) -lt $until)
    return $false
}
# Text codes become symbols that the console font can draw
function Add-Emoji($text) {
    $map = [ordered]@{ ':)' = 0x263A; ':D' = 0x263B; '<3' = 0x2665; ':note:' = 0x266B; ':sun:' = 0x263C; ':star:' = 0x2022; ':up:' = 0x2191 }
    foreach ($key in $map.Keys) { $text = $text.Replace($key, [string][char]$map[$key]) }
    return $text
}
# Passphrase mode: AES encryption plus an HMAC tag, with a new random salt every time
function Get-PassKeys($pass, [byte[]]$salt) {
    $kdf = New-Object Security.Cryptography.Rfc2898DeriveBytes ($pass, $salt, 600000, [Security.Cryptography.HashAlgorithmName]::SHA256)
    return @{ Enc = $kdf.GetBytes(32); Mac = $kdf.GetBytes(32) }
}
function Protect-Bytes([byte[]]$data, $pass) {
    [byte[]]$salt = Get-Random-Bytes 16
    $k = Get-PassKeys $pass $salt
    $aes = [Security.Cryptography.Aes]::Create()
    $aes.Key = $k.Enc
    $aes.IV = Get-Random-Bytes 16
    [byte[]]$body = $salt + $aes.IV + $aes.CreateEncryptor().TransformFinalBlock($data, 0, $data.Length)
    $hmac = New-Object Security.Cryptography.HMACSHA256 (,$k.Mac)
    [byte[]]$all = $body + $hmac.ComputeHash($body)
    return ,$all
}
function Unprotect-Bytes([byte[]]$all, $pass) {
    if ($all.Length -lt 80) { throw "It is damaged or incomplete." }
    $body = New-Object byte[] ($all.Length - 32)
    [Array]::Copy($all, 0, $body, 0, $body.Length)
    $tag = New-Object byte[] 32
    [Array]::Copy($all, $body.Length, $tag, 0, 32)
    $salt = New-Object byte[] 16
    [Array]::Copy($body, 0, $salt, 0, 16)
    $iv = New-Object byte[] 16
    [Array]::Copy($body, 16, $iv, 0, 16)
    $k = Get-PassKeys $pass $salt
    $hmac = New-Object Security.Cryptography.HMACSHA256 (,$k.Mac)
    if ([Convert]::ToBase64String($tag) -ne [Convert]::ToBase64String($hmac.ComputeHash($body))) { throw "Wrong passphrase, or it was changed." }
    $aes = [Security.Cryptography.Aes]::Create()
    $aes.Key = $k.Enc
    $aes.IV = $iv
    $plain = $aes.CreateDecryptor().TransformFinalBlock($body, 32, $body.Length - 32)
    return ,$plain
}
function Protect-Text($text, $pass) {
    return 'KZ1:' + [Convert]::ToBase64String((Protect-Bytes ([Text.Encoding]::UTF8.GetBytes($text)) $pass))
}
function Unprotect-Text($blob, $pass) {
    $blob = $blob -replace '\s', ''
    if (-not $blob.StartsWith('KZ1:')) { throw "That isn't a KZ1 message." }
    try { [byte[]]$all = [Convert]::FromBase64String($blob.Substring(4)) } catch { throw "The message is damaged or incomplete." }
    return [Text.Encoding]::UTF8.GetString((Unprotect-Bytes $all $pass))
}
# six words picked at random from a list of 2048
function New-Passphrase {
    $list = (@'
abandon ability able about above absent absorb abstract absurd abuse access accident account accuse achieve acid
acoustic acquire across act action actor actress actual adapt add addict address adjust admit adult advance
advice aerobic affair afford afraid again age agent agree ahead aim air airport aisle alarm album
alcohol alert alien all alley allow almost alone alpha already also alter always amateur amazing among
amount amused analyst anchor ancient anger angle angry animal ankle announce annual another answer antenna antique
anxiety any apart apology appear apple approve april arch arctic area arena argue arm armed armor
army around arrange arrest arrive arrow art artefact artist artwork ask aspect assault asset assist assume
asthma athlete atom attack attend attitude attract auction audit august aunt author auto autumn average avocado
avoid awake aware away awesome awful awkward axis baby bachelor bacon badge bag balance balcony ball
bamboo banana banner bar barely bargain barrel base basic basket battle beach bean beauty because become
beef before begin behave behind believe below belt bench benefit best betray better between beyond bicycle
bid bike bind biology bird birth bitter black blade blame blanket blast bleak bless blind blood
blossom blouse blue blur blush board boat body boil bomb bone bonus book boost border boring
borrow boss bottom bounce box boy bracket brain brand brass brave bread breeze brick bridge brief
bright bring brisk broccoli broken bronze broom brother brown brush bubble buddy budget buffalo build bulb
bulk bullet bundle bunker burden burger burst bus business busy butter buyer buzz cabbage cabin cable
cactus cage cake call calm camera camp can canal cancel candy cannon canoe canvas canyon capable
capital captain car carbon card cargo carpet carry cart case cash casino castle casual cat catalog
catch category cattle caught cause caution cave ceiling celery cement census century cereal certain chair chalk
champion change chaos chapter charge chase chat cheap check cheese chef cherry chest chicken chief child
chimney choice choose chronic chuckle chunk churn cigar cinnamon circle citizen city civil claim clap clarify
claw clay clean clerk clever click client cliff climb clinic clip clock clog close cloth cloud
clown club clump cluster clutch coach coast coconut code coffee coil coin collect color column combine
come comfort comic common company concert conduct confirm congress connect consider control convince cook cool copper
copy coral core corn correct cost cotton couch country couple course cousin cover coyote crack cradle
craft cram crane crash crater crawl crazy cream credit creek crew cricket crime crisp critic crop
cross crouch crowd crucial cruel cruise crumble crunch crush cry crystal cube culture cup cupboard curious
current curtain curve cushion custom cute cycle dad damage damp dance danger daring dash daughter dawn
day deal debate debris decade december decide decline decorate decrease deer defense define defy degree delay
deliver demand demise denial dentist deny depart depend deposit depth deputy derive describe desert design desk
despair destroy detail detect develop device devote diagram dial diamond diary dice diesel diet differ digital
dignity dilemma dinner dinosaur direct dirt disagree discover disease dish dismiss disorder display distance divert divide
divorce dizzy doctor document dog doll dolphin domain donate donkey donor door dose double dove draft
dragon drama drastic draw dream dress drift drill drink drip drive drop drum dry duck dumb
dune during dust dutch duty dwarf dynamic eager eagle early earn earth easily east easy echo
ecology economy edge edit educate effort egg eight either elbow elder electric elegant element elephant elevator
elite else embark embody embrace emerge emotion employ empower empty enable enact end endless endorse enemy
energy enforce engage engine enhance enjoy enlist enough enrich enroll ensure enter entire entry envelope episode
equal equip era erase erode erosion error erupt escape essay essence estate eternal ethics evidence evil
evoke evolve exact example excess exchange excite exclude excuse execute exercise exhaust exhibit exile exist exit
exotic expand expect expire explain expose express extend extra eye eyebrow fabric face faculty fade faint
faith fall false fame family famous fan fancy fantasy farm fashion fat fatal father fatigue fault
favorite feature february federal fee feed feel female fence festival fetch fever few fiber fiction field
figure file film filter final find fine finger finish fire firm first fiscal fish fit fitness
fix flag flame flash flat flavor flee flight flip float flock floor flower fluid flush fly
foam focus fog foil fold follow food foot force forest forget fork fortune forum forward fossil
foster found fox fragile frame frequent fresh friend fringe frog front frost frown frozen fruit fuel
fun funny furnace fury future gadget gain galaxy gallery game gap garage garbage garden garlic garment
gas gasp gate gather gauge gaze general genius genre gentle genuine gesture ghost giant gift giggle
ginger giraffe girl give glad glance glare glass glide glimpse globe gloom glory glove glow glue
goat goddess gold good goose gorilla gospel gossip govern gown grab grace grain grant grape grass
gravity great green grid grief grit grocery group grow grunt guard guess guide guilt guitar gun
gym habit hair half hammer hamster hand happy harbor hard harsh harvest hat have hawk hazard
head health heart heavy hedgehog height hello helmet help hen hero hidden high hill hint hip
hire history hobby hockey hold hole holiday hollow home honey hood hope horn horror horse hospital
host hotel hour hover hub huge human humble humor hundred hungry hunt hurdle hurry hurt husband
hybrid ice icon idea identify idle ignore ill illegal illness image imitate immense immune impact impose
improve impulse inch include income increase index indicate indoor industry infant inflict inform inhale inherit initial
inject injury inmate inner innocent input inquiry insane insect inside inspire install intact interest into invest
invite involve iron island isolate issue item ivory jacket jaguar jar jazz jealous jeans jelly jewel
job join joke journey joy judge juice jump jungle junior junk just kangaroo keen keep ketchup
key kick kid kidney kind kingdom kiss kit kitchen kite kitten kiwi knee knife knock know
lab label labor ladder lady lake lamp language laptop large later latin laugh laundry lava law
lawn lawsuit layer lazy leader leaf learn leave lecture left leg legal legend leisure lemon lend
length lens leopard lesson letter level liar liberty library license life lift light like limb limit
link lion liquid list little live lizard load loan lobster local lock logic lonely long loop
lottery loud lounge love loyal lucky luggage lumber lunar lunch luxury lyrics machine mad magic magnet
maid mail main major make mammal man manage mandate mango mansion manual maple marble march margin
marine market marriage mask mass master match material math matrix matter maximum maze meadow mean measure
meat mechanic medal media melody melt member memory mention menu mercy merge merit merry mesh message
metal method middle midnight milk million mimic mind minimum minor minute miracle mirror misery miss mistake
mix mixed mixture mobile model modify mom moment monitor monkey monster month moon moral more morning
mosquito mother motion motor mountain mouse move movie much muffin mule multiply muscle museum mushroom music
must mutual myself mystery myth naive name napkin narrow nasty nation nature near neck need negative
neglect neither nephew nerve nest net network neutral never news next nice night noble noise nominee
noodle normal north nose notable note nothing notice novel now nuclear number nurse nut oak obey
object oblige obscure observe obtain obvious occur ocean october odor off offer office often oil okay
old olive olympic omit once one onion online only open opera opinion oppose option orange orbit
orchard order ordinary organ orient original orphan ostrich other outdoor outer output outside oval oven over
own owner oxygen oyster ozone pact paddle page pair palace palm panda panel panic panther paper
parade parent park parrot party pass patch path patient patrol pattern pause pave payment peace peanut
pear peasant pelican pen penalty pencil people pepper perfect permit person pet phone photo phrase physical
piano picnic picture piece pig pigeon pill pilot pink pioneer pipe pistol pitch pizza place planet
plastic plate play please pledge pluck plug plunge poem poet point polar pole police pond pony
pool popular portion position possible post potato pottery poverty powder power practice praise predict prefer prepare
present pretty prevent price pride primary print priority prison private prize problem process produce profit program
project promote proof property prosper protect proud provide public pudding pull pulp pulse pumpkin punch pupil
puppy purchase purity purpose purse push put puzzle pyramid quality quantum quarter question quick quit quiz
quote rabbit raccoon race rack radar radio rail rain raise rally ramp ranch random range rapid
rare rate rather raven raw razor ready real reason rebel rebuild recall receive recipe record recycle
reduce reflect reform refuse region regret regular reject relax release relief rely remain remember remind remove
render renew rent reopen repair repeat replace report require rescue resemble resist resource response result retire
retreat return reunion reveal review reward rhythm rib ribbon rice rich ride ridge rifle right rigid
ring riot ripple risk ritual rival river road roast robot robust rocket romance roof rookie room
rose rotate rough round route royal rubber rude rug rule run runway rural sad saddle sadness
safe sail salad salmon salon salt salute same sample sand satisfy satoshi sauce sausage save say
scale scan scare scatter scene scheme school science scissors scorpion scout scrap screen script scrub sea
search season seat second secret section security seed seek segment select sell seminar senior sense sentence
series service session settle setup seven shadow shaft shallow share shed shell sheriff shield shift shine
ship shiver shock shoe shoot shop short shoulder shove shrimp shrug shuffle shy sibling sick side
siege sight sign silent silk silly silver similar simple since sing siren sister situate six size
skate sketch ski skill skin skirt skull slab slam sleep slender slice slide slight slim slogan
slot slow slush small smart smile smoke smooth snack snake snap sniff snow soap soccer social
sock soda soft solar soldier solid solution solve someone song soon sorry sort soul sound soup
source south space spare spatial spawn speak special speed spell spend sphere spice spider spike spin
spirit split spoil sponsor spoon sport spot spray spread spring spy square squeeze squirrel stable stadium
staff stage stairs stamp stand start state stay steak steel stem step stereo stick still sting
stock stomach stone stool story stove strategy street strike strong struggle student stuff stumble style subject
submit subway success such sudden suffer sugar suggest suit summer sun sunny sunset super supply supreme
sure surface surge surprise surround survey suspect sustain swallow swamp swap swarm swear sweet swift swim
swing switch sword symbol symptom syrup system table tackle tag tail talent talk tank tape target
task taste tattoo taxi teach team tell ten tenant tennis tent term test text thank that
theme then theory there they thing this thought three thrive throw thumb thunder ticket tide tiger
tilt timber time tiny tip tired tissue title toast tobacco today toddler toe together toilet token
tomato tomorrow tone tongue tonight tool tooth top topic topple torch tornado tortoise toss total tourist
toward tower town toy track trade traffic tragic train transfer trap trash travel tray treat tree
trend trial tribe trick trigger trim trip trophy trouble truck true truly trumpet trust truth try
tube tuition tumble tuna tunnel turkey turn turtle twelve twenty twice twin twist two type typical
ugly umbrella unable unaware uncle uncover under undo unfair unfold unhappy uniform unique unit universe unknown
unlock until unusual unveil update upgrade uphold upon upper upset urban urge usage use used useful
useless usual utility vacant vacuum vague valid valley valve van vanish vapor various vast vault vehicle
velvet vendor venture venue verb verify version very vessel veteran viable vibrant vicious victory video view
village vintage violin virtual virus visa visit visual vital vivid vocal voice void volcano volume vote
voyage wage wagon wait walk wall walnut want warfare warm warrior wash wasp waste water wave
way wealth weapon wear weasel weather web wedding weekend weird welcome west wet whale what wheat
wheel when where whip whisper wide width wife wild will win window wine wing wink winner
winter wire wisdom wise wish witness wolf woman wonder wood wool word work world worry worth
wrap wreck wrestle wrist write wrong yard year yellow you young youth zebra zero zone zoo
'@ -split '\s+') | Where-Object { $_ }
    $r = Get-Random-Bytes 12
    return (0..5 | ForEach-Object { $list[[BitConverter]::ToUInt16($r, $_ * 2) % 2048] }) -join '-'
}
# a name that doesn't overwrite anything already there
function Get-FreePath($path) {
    $new = $path
    $n = 2
    while (Test-Path -LiteralPath $new) {
        $name = [IO.Path]::GetFileNameWithoutExtension($path) + " ($n)" + [IO.Path]::GetExtension($path)
        $new = Join-Path ([IO.Path]::GetDirectoryName($path)) $name
        $n++
    }
    return $new
}
# encrypts a file to NAME.kz, or turns a .kz file back into the original
function Start-FileMode {
    $path = (Read-Host "${margin}Drag a file here and press Enter").Trim().Trim('"', "'")
    if (-not $path) { return }
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Write-Host "${margin}[!] I can't find that file."; return }
    $file = Get-Item -LiteralPath $path
    if ($file.Length -gt 5MB) { Write-Host "${margin}[!] That file is over 5 MB. Pick a smaller one."; return }
    $open = $file.Extension -eq '.kz'
    while ($true) {
        $pass = Read-Hidden "Passphrase (Enter to cancel)"
        if (-not $pass) { return }
        try {
            $data = [IO.File]::ReadAllBytes($file.FullName)
            if ($open) {
                $result = Unprotect-Bytes $data $pass
                $target = Get-FreePath ($file.FullName.Substring(0, $file.FullName.Length - 3))
            } else {
                if ((Read-Hidden "Passphrase again") -cne $pass) { throw "The passphrases don't match." }
                if ($pass.Length -lt 16) { Write-Host "${margin}[!] Short passphrases are easy to guess. Several random words is better." }
                $result = Protect-Bytes $data $pass
                $target = Get-FreePath ($file.FullName + '.kz')
            }
            [IO.File]::WriteAllBytes($target, $result)
            Write-Host "${margin}[+] Saved:"
            Write-Block $target
            if (-not $open) { Write-Host "${margin}The original file is still there, unchanged." }
            return
        } catch {
            Write-Host "${margin}[!] $($_.Exception.Message)"
            if ($_.Exception.Message -notmatch "Wrong passphrase|don't match") { return }
        }
    }
}
# how far the chat, passphrase and encrypt/decrypt screens sit in from the left edge
$margin = ' ' * 4
# print text with the same margin on every line, including lines that wrap
function Write-Block($text) {
    $room = [Math]::Max(20, [Console]::WindowWidth - 2 * $margin.Length)
    foreach ($line in ($text -split "`r?`n")) {
        do {
            $n = [Math]::Min($room, $line.Length)
            if ($n -lt $line.Length -and [char]::IsHighSurrogate($line[$n - 1])) { $n-- }
            Write-Host ($margin + $line.Substring(0, $n))
            $line = $line.Substring($n)
        } while ($line.Length)
    }
}
function Read-Hidden($prompt) {
    $secure = Read-Host "$margin$prompt" -AsSecureString
    return (New-Object Net.NetworkCredential('', $secure)).Password
}
function Read-Message($prompt) {
    $text = Read-Host "$margin$prompt (Enter = use clipboard)"
    if (-not $text) {
        try { $text = "$(Get-Clipboard -Raw -ErrorAction Stop)".Trim() } catch { $text = '' }
        if ($text) { Write-Host "${margin}[+] Using $($text.Length) characters from the clipboard." }
        else { Write-Host "${margin}[!] The clipboard has no text." }
    }
    return $text
}
function Show-Help {
    Clear-Host
    Write-Host ''
    Write-Block @'
HELP

1  ENCRYPT          Turns words into numbers (A=1, B=2). Fun, but easy to crack.

2  DECRYPT          Turns those numbers back into words.

3  CIPHER CHAT      Live encrypted chat. One of you hosts, the other joins
                    with the host's address and secret code.
                    Tor mode hides both IP addresses.
                    Type /help inside the chat for its commands.

4  COLOUR           Green, red or blue text.

5  PASSPHRASE MODE  Stronger encryption for messages and files. You both
                    need the same passphrase. G makes one for you.

6  SELF DESTRUCT    Clears your clipboard and the screen, then closes.
                    No files are deleted.

7  HOW TO USE       Step by step guide to Cipher Chat.

SAFETY CHECK
Just for fun:   1 and 2. Anyone can turn the numbers back into words.
Secure:         3 (chat) and 5 (passphrase mode).
 - Use a long passphrase. G makes a good one.
 - Send codes and passphrases another way, not beside the message.
 - In chat, Direct mode does not hide your IP address.
 - Only accept files from people you trust.
 - Nothing here protects a computer that already has a virus.

On 1, 2 and 5, press Enter on an empty message to use your clipboard.
'@
}
function Show-ChatGuide {
    Clear-Host
    Write-Host ''
    $left = @'
HOW TO USE CIPHER CHAT

BEFORE YOU START
 - You both need the same version of this file.
 - Pick the same connection type:
   Tor     hides both IP addresses. You both need Tor
           Browser or Tor Expert Bundle (torproject.org).
   Direct  for the same Wi-Fi, or both on Tailscale.

IF YOU ARE HOSTING
 1. Choose 3 on the main menu.
 2. Type a nickname.
 3. Type H to host.
 4. Press Enter for Tor, or type D for Direct.
    If Tor isn't found, drag tor.exe into the window.
    With Direct, allow it if the Windows firewall asks.
 5. Wait for your address and secret code.
 6. Send both to your friend in a private app.
    Leave this window open.

IF YOU ARE JOINING
 1. Choose 3 on the main menu.
 2. Type a nickname.
 3. Type J to join.
 4. Choose the same connection type as the host.
 5. Enter the host's address (.onion for Tor,
    IP address for Direct).
 6. Enter the secret code.
'@ -split "`r?`n"
    $right = @'


CHATTING
When you see "Encrypted link", type and press Enter.

 /help           show the commands
 /nick NAME      change your nickname
 /paste          send the text on your clipboard
 /send FILE      send a file up to 5 MB (drag it in)
 /accept         take a file (saved to Downloads)
 /decline        refuse a file
 /cancel         stop a file
 /beep on|off    message sound
 /clear          clear your screen
 /quit           leave the chat

IF IT WON'T CONNECT
 - Check the address and code, and that the host
   is still waiting.
 - Tor can take a few minutes. Some networks block it.
 - Press Esc to cancel while waiting.
'@ -split "`r?`n"
    $wide = ($left | Measure-Object -Property Length -Maximum).Maximum + 4
    $need = $wide + ($right | Measure-Object -Property Length -Maximum).Maximum + 2 * $margin.Length
    # side by side if the window is wide enough, otherwise one under the other
    if ([Console]::WindowWidth -gt $need) {
        for ($i = 0; $i -lt [Math]::Max($left.Count, $right.Count); $i++) {
            Write-Host ($margin + "$($left[$i])".PadRight($wide) + "$($right[$i])")
        }
    } else {
        Write-Block ($left -join "`n")
        Write-Block (($right | Select-Object -Skip 1) -join "`n")
    }
}
function Start-PassMode {
    $way = Read-Host "${margin}[E]ncrypt, [D]ecrypt, [F]ile or [G]enerate a passphrase"
    if ($way -eq 'f') { Start-FileMode; return }
    if ($way -eq 'g') {
        Write-Host "${margin}Your new passphrase (type it with the dashes):"
        Write-Block (New-Passphrase)
        Write-Host "${margin}Write it down somewhere safe. It isn't saved."
        return
    }
    if ($way -ne 'e' -and $way -ne 'd') { return }
    $msg = Read-Message "kenzo@decoder> message"
    if (-not $msg) { return }
    while ($true) {
        $pass = Read-Hidden "Passphrase (Enter to cancel)"
        if (-not $pass) { return }
        try {
            if ($way -eq 'e') {
                if ((Read-Hidden "Passphrase again") -cne $pass) { throw "The passphrases don't match." }
                if ($pass.Length -lt 16) { Write-Host "${margin}[!] Short passphrases are easy to guess. Several random words is better." }
                $result = Protect-Text $msg $pass
            } else {
                $result = (Unprotect-Text $msg $pass) -replace '[\p{C}-[\r\n\t\p{Cs}\u200D]]', ''
            }
            Write-Host ""
            Write-Host "${margin}>> OUTPUT:"
            Write-Block $result
            # only the scrambled version goes on the clipboard, never the readable message
            if ($way -eq 'e') {
                try { Set-Clipboard -Value $result -ErrorAction Stop; Write-Host "${margin}[+] Copied to clipboard. Ctrl+V to send." } catch { }
            }
            return
        } catch {
            Write-Host "${margin}[!] $($_.Exception.Message)"
            # only a passphrase mistake is worth another go; a damaged message is not
            if ($_.Exception.Message -notmatch "Wrong passphrase|don't match") { return }
        }
    }
}

function Start-LeftSound {
    try { [Console]::Beep(660, 150); [Console]::Beep(440, 250) } catch { }
}
$torPort = 9251
function Find-Tor {
    $saved = Join-Path $env:APPDATA 'kenzokayy-tor-path.txt'
    $places = @()
    if (Test-Path -LiteralPath $saved) { $places += "$(Get-Content -LiteralPath $saved -Encoding UTF8 -TotalCount 1)".Trim() }
    if ($env:SELF) { $here = Split-Path $env:SELF; $places += "$here\tor\tor.exe", "$here\tor.exe" }
    if ($env:USERPROFILE) {
        foreach ($d in 'Desktop', 'OneDrive\Desktop', 'Downloads') { $places += "$env:USERPROFILE\$d\Tor Browser\Browser\TorBrowser\Tor\tor.exe" }
    }
    foreach ($p in $places) { if ($p -and (Test-Path -LiteralPath $p -PathType Leaf)) { return $p } }
    Write-Host "${margin}Tor wasn't found. Get the Tor Expert Bundle or Tor Browser from torproject.org"
    $p = (Read-Host "${margin}Then drag tor.exe here and press Enter (Enter to cancel)").Trim().Trim('"', "'")
    if (-not $p) { return $null }
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { throw "I can't find that file." }
    try { Set-Content -LiteralPath $saved -Value $p -Encoding UTF8 -ErrorAction Stop } catch { }
    return $p
}
# starts our own copy of Tor. A host also gets a fresh .onion address each time.
function Start-Tor([bool]$hosting) {
    $exe = Find-Tor
    if (-not $exe) { return $null }
    $dir = Join-Path $env:APPDATA 'kenzokayy-tor'
    $onionDir = Join-Path $dir 'onion'
    $log = Join-Path $dir 'tor.log'
    $torrc = Join-Path $dir 'torrc'
    $null = New-Item -ItemType Directory -Force -Path $dir
    Remove-Item -LiteralPath $onionDir, $log -Recurse -Force -ErrorAction SilentlyContinue
    $slash = $dir.Replace('\', '/')
    $lines = @(
        "SocksPort 127.0.0.1:$torPort",
        "DataDirectory `"$slash/data`"",
        "Log notice file $slash/tor.log",   # no quotes here: Tor would treat them as part of the name
        "__OwningControllerProcess $PID"
    )
    if ($hosting) { $lines += "HiddenServiceDir `"$slash/onion`"", "HiddenServicePort 5050 127.0.0.1:5050" }
    [IO.File]::WriteAllLines($torrc, [string[]]$lines)

    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $exe
    $info.Arguments = "-f `"$torrc`""
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $proc = [Diagnostics.Process]::Start($info)
    # collect whatever Tor prints, so a failure can be explained
    $said = $proc.StandardOutput.ReadToEndAsync()
    $complained = $proc.StandardError.ReadToEndAsync()
    $ready = $false
    try {
        Write-Host "${margin}Starting Tor, this can take a minute... (Esc cancels)"
        $until = (Get-Date).AddSeconds(120)
        while ((Get-Date) -lt $until) {
            $text = "$(Get-Content -LiteralPath $log -Raw -ErrorAction SilentlyContinue)"
            if ($text -match 'Bootstrapped 100%') { $ready = $true; break }
            if ($proc.HasExited) {
                $all = "$($said.Result)`n$($complained.Result)`n$(Get-Content -LiteralPath $log -Raw -ErrorAction SilentlyContinue)"
                $why = @($all -split "`r?`n" | Where-Object { $_ -match '\[(warn|err)\]' } | Select-Object -Unique -Last 8)
                if (-not $why) { $why = @($all -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -Last 8) }
                Write-Host "${margin}Tor stopped. Exit code: $($proc.ExitCode). Tor used: $exe"
                foreach ($line in $why) { Write-Block $line }
                if (-not $why) { Write-Host "${margin}Tor printed nothing at all." }
                throw "Tor closed straight away. Take a screenshot of the lines above."
            }
            if (Wait-OrCancel 500) { return $null }
        }
        if (-not $ready) { throw "Tor couldn't connect. Your network may be blocking it. Details: $log" }
        $onion = ''
        if ($hosting) { $onion = "$(Get-Content -LiteralPath (Join-Path $onionDir 'hostname') -TotalCount 1)".Trim() }
        return @{ Process = $proc; Onion = $onion }
    } finally {
        if (-not $ready -and -not $proc.HasExited) { $proc.Kill() }
    }
}
# asks our Tor (SOCKS5) to connect to the host's .onion address
function Connect-Onion($onion) {
    foreach ($try in 1..6) {
        $t = $null
        try {
            $t = New-Object Net.Sockets.TcpClient ('127.0.0.1', $torPort)
            $n = $t.GetStream()
            $n.ReadTimeout = 90000
            $n.Write([byte[]](5, 1, 0), 0, 3)
            $null = Read-Exact $n 2
            $name = [Text.Encoding]::ASCII.GetBytes($onion)
            [byte[]]$ask = @(5, 1, 0, 3, $name.Length) + $name + @(19, 186)   # port 5050
            $n.Write($ask, 0, $ask.Length)
            $reply = Read-Exact $n 4
            if ($reply[1] -ne 0) { throw "no answer" }
            $rest = 6
            if ($reply[3] -eq 4) { $rest = 18 }
            elseif ($reply[3] -eq 3) { $rest = (Read-Exact $n 1)[0] + 2 }
            $null = Read-Exact $n $rest
            return $t
        } catch {
            if ($t) { $t.Close() }
            if ($try -eq 6) { throw "Couldn't reach that .onion address. Check it, and that your friend is still hosting." }
            Write-Host "${margin}Not reachable yet, trying again... (Esc cancels)"
            if (Wait-OrCancel 5000) { return $null }
        }
    }
}
# a safe file name from whatever the other side sent
function Get-SafeName($name) {
    $name = ($name -split '[\\/]')[-1] -replace '[\p{C}<>:"|?*]', ''
    $name = $name.Trim().TrimEnd('.', ' ')
    if (-not $name) { $name = 'file' }
    if ($name -match '^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])(\.|$)') { $name = "_$name" }
    if ($name.Length -gt 100) { $name = $name.Substring($name.Length - 100) }
    return $name
}
# saves a received file to Downloads and marks it as coming from somewhere else
function Save-Received($name, [byte[]]$bytes) {
    $folder = Join-Path $env:USERPROFILE 'Downloads'
    $null = New-Item -ItemType Directory -Force -Path $folder
    $target = Get-FreePath (Join-Path $folder $name)
    [IO.File]::WriteAllBytes($target, $bytes)
    try { Set-Content -LiteralPath $target -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3" -ErrorAction Stop } catch { }
    return $target
}
function Start-Chat {
    $listener = $null
    $client = $null
    $tor = $null
    try {
        $nickFile = Join-Path $env:APPDATA 'kenzokayy-nick.txt'
        $lastName = ''
        if (Test-Path -LiteralPath $nickFile) { $lastName = "$(Get-Content -LiteralPath $nickFile -Encoding UTF8 -TotalCount 1)".Trim() }
        $hint = ''
        if ($lastName) { $hint = " (Enter for $lastName)" }
        $name = (Read-Host "${margin}Your nickname$hint") -replace '[\p{C}-[\p{Cs}\u200D]]', ''
        if (-not $name) { $name = $lastName }
        if (-not $name) { $name = 'anon' }
        if ($name.Length -gt 20) { $name = $name.Substring(0, 20) }
        try { Set-Content -LiteralPath $nickFile -Value $name -Encoding UTF8 -ErrorAction Stop } catch { }
        $role = Read-Host "${margin}[H]ost or [J]oin"
        if ($role -ne 'h' -and $role -ne 'j') { return }
        $onTor = (Read-Host "${margin}[T]or (hides IP addresses) or [D]irect, Enter for Tor") -ne 'd'
        if ($onTor) {
            $tor = Start-Tor ($role -eq 'h')
            if (-not $tor) { return }
        }
        $readWait = 15000
        $lost = 20
        if ($onTor) { $readWait = 60000; $lost = 60 }
        if ($role -eq 'h') {
            $raw = Get-Random-Bytes 16
            $code = -join ($raw | ForEach-Object { 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'[$_ % 32] })
            if ($onTor) {
                Write-Host "${margin}Your address (new every time you host):"
                Write-Block $tor.Onion
                try { Set-Clipboard -Value $tor.Onion -ErrorAction Stop; Write-Host "${margin}[+] Address copied to clipboard." } catch { }
            } else {
                Write-Host "${margin}Your IP address (100.x for Tailscale, 192.168.x for same Wi-Fi):"
                [Net.Dns]::GetHostAddresses([Net.Dns]::GetHostName()) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | ForEach-Object { Write-Host "${margin}    $_" }
            }
            Write-Host "${margin}Secret code: $($code -replace '(....)(?!$)', '$1-')"
            Write-Host "${margin}Give your friend both. Waiting... (Esc cancels)"
            $listener = New-Object Net.Sockets.TcpListener ($(if ($onTor) { [Net.IPAddress]::Loopback } else { [Net.IPAddress]::Any }), 5050)
            $listener.Start()
        } elseif ($role -eq 'j') {
            if ($onTor) {
                $ip = (Read-Message "Host's .onion address").Trim()
                if ($ip -notmatch '^[a-z2-7]{56}\.onion$') { throw "That isn't a .onion address." }
            } else {
                $ipFile = Join-Path $env:APPDATA 'kenzokayy-ip.txt'
                $last = ''
                if (Test-Path -LiteralPath $ipFile) { $last = "$(Get-Content -LiteralPath $ipFile -TotalCount 1)".Trim() }
                $hint = ''
                if ($last) { $hint = " (Enter for $last)" }
                $ip = (Read-Host "${margin}Host's IP address$hint").Trim()
                if (-not $ip) { $ip = $last }
            }
            $code = Read-Host "${margin}Secret code"
        } else { return }
        $code = ($code -replace '[\s-]', '').ToUpperInvariant()

        $typed = ''
        $beep = $true
        $linked = $false
        $tries = 0
        while ($true) {
            try {
                if ($role -eq 'h') {
                    while (-not $listener.Pending()) { if (Wait-OrCancel 100) { return } }
                    $client = $listener.AcceptTcpClient()
                } else {
                    if ($onTor) {
                        $client = Connect-Onion $ip
                        if (-not $client) { return }
                    } else {
                        $client = New-Object Net.Sockets.TcpClient ($ip, 5050)
                        try { Set-Content -LiteralPath $ipFile -Value $ip -ErrorAction Stop } catch { }
                    }
                }
                $s = $client.GetStream()
                $s.ReadTimeout = $readWait
                $s.WriteTimeout = $readWait
                $mine = Get-Random-Bytes 16
                $s.Write($mine, 0, 16)
                $theirs = Read-Exact $s 16
                if ($role -eq 'h') { [byte[]]$salt = $mine + $theirs; $me = 1; $them = 2 }
                else { [byte[]]$salt = $theirs + $mine; $me = 2; $them = 1 }
                $kdf = New-Object Security.Cryptography.Rfc2898DeriveBytes ($code, $salt, 100000)
                $c = @{ Stream = $s; Enc = $kdf.GetBytes(32); Mac = $kdf.GetBytes(32); Me = $me; Them = $them; Out = 0; In = 0 }
                Send-Secure $c $name
                $peer = (Receive-Secure $c) -replace '[\p{C}-[\p{Cs}\u200D]]', ''
                $linked = $true
                $tries = 0
                Write-Host "${margin}[+] Encrypted link with $peer. Type /help for commands."

                $heard = Get-Date
                $pinged = Get-Date
                $redraw = $true
                $typingUntil = $heard
                $typingSent = $heard.AddSeconds(-5)
                $wasTyping = $false
                # file transfer: one at a time, forgotten if the link drops
                $peerVersion = 0
                $out = $null    # file we are sending
                $offer = $null  # file they offered us
                $got = $null    # file we are receiving
                # older copies show this as an ordinary message, which warns that side too
                Send-Secure $c ([string][char]8 + "I'm on version $version")
                $checkBy = (Get-Date).AddSeconds($(if ($onTor) { 30 } else { 6 }))
                while ($true) {
                    $width = [Console]::WindowWidth - 1
                    $clear = "`r" + (' ' * $width) + "`r"
                    if (((Get-Date) - $pinged).TotalSeconds -ge 5) { Send-Secure $c ([string][char]5); $pinged = Get-Date }
                    if ($s.DataAvailable) {
                        $in = Receive-Secure $c
                        $heard = Get-Date
                        # 1 = file messages, always followed by a letter saying which kind
                        if ($in.Length -gt 1 -and $in[0] -eq [char]1) {
                            $kind = [string]$in[1]
                            $body = $in.Substring(2)
                            $say = $null
                            if ($kind -ceq 'O' -and $body -match '^(\d{1,7})\|(.+)$') {
                                $size = [int]$Matches[1]
                                $fname = Get-SafeName $Matches[2]
                                if ($out -or $offer -or $got -or $size -gt 5MB) { Send-Secure $c ([string][char]1 + 'N') }
                                else {
                                    $offer = @{ Name = $fname; Size = $size }
                                    $say = "[*] $peer wants to send '$fname' ($([Math]::Ceiling($size / 1KB)) KB). Type /accept or /decline. Only accept files you expect; programs and scripts can harm your computer."
                                }
                            } elseif ($kind -ceq 'Y' -and $out) {
                                $out.Go = $true
                                $say = "[*] Sending '$($out.Name)'... (/cancel stops it)"
                            } elseif ($kind -ceq 'N' -and $out) {
                                $say = "[!] $peer didn't take '$($out.Name)'."
                                $out = $null
                            } elseif ($kind -ceq 'D' -and $got) {
                                [byte[]]$piece = [Convert]::FromBase64String($body)
                                if ($got.Data.Length + $piece.Length -gt $got.Size) { throw "Bad data received." }
                                $got.Data.Write($piece, 0, $piece.Length)
                            } elseif ($kind -ceq 'E' -and $got) {
                                if ($got.Data.Length -ne $got.Size) { $say = "[!] The file arrived incomplete, so it wasn't saved." }
                                else {
                                    try { $say = "[+] Saved: $(Save-Received $got.Name $got.Data.ToArray())" }
                                    catch { $say = "[!] Couldn't save the file: $($_.Exception.Message)" }
                                }
                                $got = $null
                            } elseif ($kind -ceq 'C' -and ($out -or $offer -or $got)) {
                                $out = $null
                                $offer = $null
                                $got = $null
                                $say = "[!] $peer cancelled the file."
                            }
                            if ($say) {
                                Write-Host -NoNewline $clear
                                Write-Block $say
                                $redraw = $true
                            }
                        }
                        elseif ($in -eq [string][char]4) { Write-Host -NoNewline $clear; Write-Host "${margin}[!] $peer left the chat."; if ($beep) { Start-LeftSound }; return }
                        if ($in.Length -gt 1 -and $in[0] -eq [char]8) {
                            $checkBy = $null
                            if ($in -match '(\d+)$') { $peerVersion = [int]$Matches[1] }
                            if ($in -match '(\d+)$' -and $Matches[1] -ne "$version") {
                                Write-Host -NoNewline $clear
                                Write-Block "[!] $peer is on version $($Matches[1]) and you are on $version. Use the same file or some things may not work."
                                $redraw = $true
                            }
                        } elseif ($in -eq [string][char]6) {
                            $typingUntil = (Get-Date).AddSeconds(3)
                        } elseif ($in.Length -gt 1 -and $in[0] -eq [char]7) {
                            $new = $in.Substring(1) -replace '[\p{C}-[\p{Cs}\u200D]]', ''
                            if ($new.Length -gt 20) { $new = $new.Substring(0, 20) }
                            if ($new) {
                                Write-Host -NoNewline $clear
                                Write-Host "${margin}[*] $peer is now $new"
                                $peer = $new
                                $redraw = $true
                            }
                        } elseif ($in -ne [string][char]5) {
                            $typingUntil = Get-Date
                            Write-Host -NoNewline $clear
                            Write-Block "[$(Get-Date -Format HH:mm)] $peer> $($in -replace '[\p{C}-[\p{Cs}\u200D]]', '')"
                            if ($beep) { try { [Console]::Beep(880, 150) } catch { } }
                            $redraw = $true
                        }
                    }
                    elseif ((((Get-Date) - $heard).TotalSeconds -gt $lost) -or ($client.Client.Poll(0, 'SelectRead') -and $client.Available -eq 0)) { throw "Connection lost." }
                    while ([Console]::KeyAvailable) {
                        $k = [Console]::ReadKey($true)
                        if ($k.Key -eq 'Enter') {
                            if ($typed -eq '/quit') { Send-Secure $c ([string][char]4); Write-Host "${margin}"; return }
                            if ($typed -eq '/clear') {
                                $typed = ''
                                Clear-Host
                                if ($env:WT_SESSION) { [Console]::Write([string][char]27 + '[3J') }
                            } elseif ($typed -eq '/help') {
                                $typed = ''
                                Write-Host -NoNewline $clear
                                Write-Host "${margin}  /help           show this list"
                                Write-Host "${margin}  /nick NAME      change your nickname"
                                Write-Host "${margin}  /paste          send what's on your clipboard"
                                Write-Host "${margin}  /beep on|off    message sound"
                                Write-Host "${margin}  /send FILE      send a file up to 5 MB (drag it in)"
                                Write-Host "${margin}  /accept         take a file they offer (saved to Downloads)"
                                Write-Host "${margin}  /decline        refuse it"
                                Write-Host "${margin}  /cancel         stop a file"
                                Write-Host "${margin}  /clear          clear the screen"
                                Write-Host "${margin}  /quit           leave the chat"
                                Write-Host "${margin}  emoji codes: :) :D <3 :note: :sun: :star: :up:"
                            } elseif ($typed -match '^/send\s+(.+)$') {
                                $path = $Matches[1].Trim().Trim('"', "'")
                                $typed = ''
                                Write-Host -NoNewline $clear
                                if ($peerVersion -ne $version) { Write-Host "${margin}[!] $peer needs the same version as you to receive files." }
                                elseif ($out -or $offer -or $got) { Write-Host "${margin}[!] Finish or /cancel the current file first." }
                                elseif (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Write-Host "${margin}[!] I can't find that file." }
                                elseif ((Get-Item -LiteralPath $path).Length -gt 5MB) { Write-Host "${margin}[!] That file is over 5 MB." }
                                else {
                                    try {
                                        $full = (Get-Item -LiteralPath $path).FullName
                                        $out = @{ Name = [IO.Path]::GetFileName($full); Data = [IO.File]::ReadAllBytes($full); At = 0; Go = $false }
                                        Send-Secure $c ([string][char]1 + 'O' + "$($out.Data.Length)|$($out.Name)")
                                        Write-Block "[*] Waiting for $peer to accept '$($out.Name)'..."
                                    } catch {
                                        $out = $null
                                        Write-Block "[!] Couldn't read that file."
                                    }
                                }
                            } elseif ($typed -eq '/accept' -or $typed -eq '/decline') {
                                $yes = $typed -eq '/accept'
                                $typed = ''
                                Write-Host -NoNewline $clear
                                if (-not $offer) { Write-Host "${margin}[!] No file is waiting." }
                                elseif ($yes) {
                                    $got = @{ Name = $offer.Name; Size = $offer.Size; Data = (New-Object IO.MemoryStream) }
                                    $offer = $null
                                    Send-Secure $c ([string][char]1 + 'Y')
                                    Write-Host "${margin}[*] Receiving... (/cancel stops it)"
                                } else {
                                    $offer = $null
                                    Send-Secure $c ([string][char]1 + 'N')
                                    Write-Host "${margin}[*] Declined."
                                }
                            } elseif ($typed -eq '/cancel') {
                                $typed = ''
                                Write-Host -NoNewline $clear
                                if ($out -or $offer -or $got) {
                                    Send-Secure $c ([string][char]1 + 'C')
                                    # a waiting offer on the other side and one in progress are both cleared by this
                                    $out = $null; $offer = $null; $got = $null
                                    Write-Host "${margin}[*] File cancelled."
                                } else { Write-Host "${margin}[!] No file to cancel." }
                            } elseif ($typed -eq '/paste') {
                                $typed = ''
                                Write-Host -NoNewline $clear
                                try { $clip = "$(Get-Clipboard -Raw -ErrorAction Stop)".Trim() } catch { $clip = '' }
                                if (-not $clip) { Write-Host "${margin}[!] The clipboard has no text." }
                                elseif ($clip.Length -gt 5000) { Write-Host "${margin}[!] That's over 5000 characters. Copy less and try again." }
                                else {
                                    foreach ($line in ($clip -split "`r?`n")) {
                                        $line = $line.Replace("`t", '    ') -replace '[\p{C}-[\p{Cs}\u200D]]', ''
                                        while ($line.Length) {
                                            $n = [Math]::Min(1000, $line.Length)
                                            if ($n -lt $line.Length -and [char]::IsHighSurrogate($line[$n - 1])) { $n-- }
                                            $part = $line.Substring(0, $n)
                                            $line = $line.Substring($n)
                                            Send-Secure $c $part
                                            Write-Block "[$(Get-Date -Format HH:mm)] $name> $part"
                                        }
                                    }
                                }
                            } elseif ($typed -match '^/nick\s+(\S.*)$') {
                                $name = $Matches[1].Trim()
                                if ($name.Length -gt 20) { $name = $name.Substring(0, 20) }
                                Send-Secure $c ([string][char]7 + $name)
                                try { Set-Content -LiteralPath $nickFile -Value $name -Encoding UTF8 -ErrorAction Stop } catch { }
                                $typed = ''
                                Write-Host -NoNewline $clear
                                Write-Host "${margin}[*] You are now $name"
                            } elseif ($typed -match '^/beep\s+(on|off)$') {
                                $beep = $Matches[1] -eq 'on'
                                $typed = ''
                                Write-Host -NoNewline $clear
                                Write-Host "${margin}[*] Beep is $(if ($beep) { 'on' } else { 'off' })"
                            } elseif ($typed.StartsWith('/')) {
                                $typed = ''
                                Write-Host -NoNewline $clear
                                Write-Host "${margin}[!] Unknown command. Type /help."
                            } elseif ($typed) {
                                $typed = Add-Emoji $typed
                                Send-Secure $c $typed
                                Write-Host -NoNewline $clear
                                Write-Block "[$(Get-Date -Format HH:mm)] $name> $typed"
                                $typed = ''
                            }
                        } elseif ($k.Key -eq 'Backspace') {
                            if ($typed) {
                                $cut = 1
                                if ($typed.Length -ge 2 -and [char]::IsLowSurrogate($typed[$typed.Length - 1])) { $cut = 2 }
                                $typed = $typed.Substring(0, $typed.Length - $cut)
                            }
                        } elseif ($k.KeyChar -ge ' ' -and $typed.Length -lt 1000) {
                            $typed += $k.KeyChar
                            if (-not $typed.StartsWith('/') -and ((Get-Date) - $typingSent).TotalSeconds -ge 2) {
                                Send-Secure $c ([string][char]6)
                                $typingSent = Get-Date
                            }
                        }
                        $redraw = $true
                    }
                    # one piece per loop, so chatting still works while a file goes
                    if ($out -and $out.Go) {
                        $n = [Math]::Min(4096, $out.Data.Length - $out.At)
                        if ($n -gt 0) {
                            Send-Secure $c ([string][char]1 + 'D' + [Convert]::ToBase64String($out.Data, $out.At, $n))
                            $out.At += $n
                        } else {
                            Send-Secure $c ([string][char]1 + 'E')
                            Write-Host -NoNewline $clear
                            Write-Block "[+] Finished sending '$($out.Name)'."
                            $out = $null
                            $redraw = $true
                        }
                    }
                    if ($checkBy -and (Get-Date) -gt $checkBy) {
                        $checkBy = $null
                        Write-Host -NoNewline $clear
                        Write-Block "[!] $peer is on an older version than your $version. Send them your file."
                        $redraw = $true
                    }
                    $isTyping = (Get-Date) -lt $typingUntil
                    if ($isTyping -ne $wasTyping) { $wasTyping = $isTyping; $redraw = $true }
                    if ($redraw) {
                        $note = ''
                        if ($isTyping) { $note = "($peer is typing) " }
                        $room = [Math]::Max(1, $width - $margin.Length - $note.Length - $name.Length - 3)
                        $view = $typed
                        if ($view.Length -gt $room) { $view = $view.Substring($view.Length - $room) }
                        Write-Host -NoNewline "$clear$margin$note$name> $view"
                        $redraw = $false
                    }
                    if (-not ($s.DataAvailable -or ($out -and $out.Go))) { Start-Sleep -Milliseconds 50 }
                }
            } catch {
                if ($client) { $client.Close() }
                if (-not $linked) {
                    if ($role -ne 'h') { throw }
                    Write-Host "${margin}[!] Someone tried to join but failed (wrong code or bad connection)."
                    Write-Host "${margin}Still waiting with the same code... (Esc cancels)"
                    continue
                }
                $tries++
                if ($tries -gt 20) { throw "Could not reconnect." }
                Write-Host "${margin}"
                Write-Host "${margin}[!] Link dropped. Reconnecting... (Esc cancels)"
                if ($beep -and $tries -eq 1) { Start-LeftSound }
                if (Wait-OrCancel 3000) { return }
            }
        }
    } catch {
        Write-Host "${margin}"
        Write-Host "${margin}[!] $($_.Exception.Message)"
    } finally {
        if ($client) { $client.Close() }
        if ($listener) { $listener.Stop() }
        if ($tor -and -not $tor.Process.HasExited) { $tor.Process.Kill() }
    }
}

# Just for show: nothing is deleted. The screen blows up, says goodbye, counts down and closes.
function Start-SelfDestruct {
    try { [Console]::CursorVisible = $false } catch { }
    # leave no messages behind: blank the clipboard (no files are deleted)
    try { Set-Clipboard -Value ' ' -ErrorAction Stop } catch { }
    $w = [Console]::WindowWidth - 1
    $h = [Console]::WindowHeight
    $blank = (' ' * ($w * $h)).ToCharArray()
    function Draw($cells) {
        $lines = for ($y = 0; $y -lt $h; $y++) { New-Object string ($cells, ($y * $w), $w) }
        [Console]::SetCursorPosition(0, [Console]::WindowTop)
        [Console]::Write($lines -join [Environment]::NewLine)
    }
    function Get-Cells($art, $top) {
        $cells = $blank.Clone()
        $wide = ($art | Measure-Object -Property Length -Maximum).Maximum
        $left = [Math]::Max(0, [int](($w - $wide) / 2))
        for ($y = 0; $y -lt $art.Count -and ($top + $y) -lt $h; $y++) {
            for ($x = 0; $x -lt $art[$y].Length -and ($left + $x) -lt $w; $x++) {
                $cells[($top + $y) * $w + $left + $x] = $art[$y][$x]
            }
        }
        return ,$cells
    }

    # explosion: every character of the menu screen flies outwards
    $ui = @($script:screen | Select-Object -Skip ([Console]::WindowTop) -First $h)
    $bits = New-Object 'System.Collections.Generic.List[object]'
    $cx = $w / 2; $cy = $ui.Count / 2
    $seen = 0
    for ($y = 0; $y -lt $ui.Count; $y++) {
        for ($x = 0; $x -lt $ui[$y].Length -and $x -lt $w; $x++) {
            if ($ui[$y][$x] -eq ' ') { continue }
            # one piece per character, plus an extra one for every second character (50% more)
            $copies = 1
            if ($seen++ % 2 -eq 0) { $copies = 2 }
            foreach ($copy in 1..$copies) {
                $push = (Get-Random -Minimum 40 -Maximum 160) / 1000
                $bits.Add(@($x, $y,
                    (($x - $cx) * $push + (Get-Random -Minimum -100 -Maximum 101) / 100),
                    (($y - $cy) * $push + (Get-Random -Minimum -50 -Maximum 51) / 100),
                    $ui[$y][$x]))
            }
        }
    }
    foreach ($step in 1..24) {
        $cells = $blank.Clone()
        foreach ($b in $bits) {
            $x = [int][Math]::Floor($b[0] + $b[2] * $step * 0.67)
            $y = [int][Math]::Floor($b[1] + $b[3] * $step * 0.67)
            if ($x -ge 0 -and $x -lt $w -and $y -ge 0 -and $y -lt $h) { $cells[$y * $w + $x] = $b[4] }
        }
        Draw $cells
        Start-Sleep -Milliseconds 30
    }

    # morph what is left into GOODBYE
    $word = @'
 ######    #######   #######  ########  ########  ##    ## ########
##    ##  ##     ## ##     ## ##     ## ##     ##  ##  ##  ##
##        ##     ## ##     ## ##     ## ##     ##   ####   ##
##   #### ##     ## ##     ## ##     ## ########     ##    ######
##    ##  ##     ## ##     ## ##     ## ##     ##    ##    ##
##    ##  ##     ## ##     ## ##     ## ##     ##    ##    ##
 ######    #######   #######  ########  ########     ##    ########
'@ -split "`r?`n"
    $top = [Math]::Max(0, [int](($h - $word.Count) / 2) - 2)
    # build the letters out of the characters that flew out in the explosion (skipping faint ones)
    $code = @($bits | ForEach-Object { $_[4] } | Where-Object { '.,:;''"`_-' -notlike "*$([WildcardPattern]::Escape([string]$_))*" })
    if (-not $code) { $code = @('0', '1') }
    $word = @($word | ForEach-Object { -join ($_.ToCharArray() | ForEach-Object { if ($_ -eq '#') { $code[(Get-Random -Maximum $code.Length)] } else { ' ' } }) })
    $goal = Get-Cells $word $top
    $grid = $cells
    $order = @(0..($grid.Length - 1) | Get-Random -Count $grid.Length)
    $chunk = [int][Math]::Ceiling($grid.Length / 30)
    for ($i = 0; $i -lt $order.Count; $i += $chunk) {
        for ($j = $i; $j -lt $i + $chunk -and $j -lt $order.Count; $j++) { $grid[$order[$j]] = $goal[$order[$j]] }
        Draw $grid
        Start-Sleep -Milliseconds 30
    }

    # countdown with LOGGING OFF flashing once a second
    $row = $top + $word.Count + 2
    foreach ($n in 3, 2, 1) {
        foreach ($text in 'L O G G I N G   O F F', '') {
            [Console]::SetCursorPosition(0, [Console]::WindowTop + [Math]::Min($row, $h - 3))
            foreach ($line in $text, '', "$n") {
                $pad = [Math]::Max(0, [int](($w - $line.Length) / 2))
                [Console]::WriteLine((' ' * $pad + $line).PadRight($w))
            }
            if ($text) {
                try { [Console]::Beep(880, 150) } catch { }
                Start-Sleep -Milliseconds 350
            } else {
                Start-Sleep -Milliseconds 500
            }
        }
    }
    [Console]::SetCursorPosition([int]($w / 2), [Console]::WindowTop + [Math]::Min($row, $h - 3) + 2)
    [Console]::Write('0')
    try { [Console]::Beep(440, 600) } catch { }
    Start-Sleep -Milliseconds 300
    # wipe the screen and its scroll-back history
    Clear-Host
}

$colourFile = Join-Path $env:APPDATA 'kenzokayy-colour.txt'
if (Test-Path -LiteralPath $colourFile) {
    $saved = "$(Get-Content -LiteralPath $colourFile -TotalCount 1)".Trim()
    if ('Green', 'Red', 'Blue' -contains $saved) { $Host.UI.RawUI.ForegroundColor = $saved }
}
$Art = @'
                                     ___.
                                 ..:'  "_
                               _"      '.
                             .::"       .|
                             ::_/"_..   _:
                            .:: '\.".|  .:
                             .::.|':.':  .'|
                              :::.  '\'|.  .
                               '::::  '\ .  |"_
                                 :::::_-:. _." '\.
                                .:':::::::-":_.   '..
                                ::.::-" :|  .:      .
                               |..'...  ..  ':._'   '
__                          ."". ||. .:    .::|
':::_                     _::_. :.  ::   |".:"_' .
  :::::_                _:..:. '|  .:  .':."-.-..
   :::::::_            _:: ' ::     .:  :|"""""":'
    .:::::::.  ._.____.".'| .::|     ._:':'...-\:
     '::::::::::_:._'_..:.:_":\____ _/__:. "'_/:.
      '::::::::::|:\:..:.   '|| ':'." :: -   __:.
        '::::::::::::\-..'___.\__:    ''  ' _/"_'
            "::::::::::.::. '\._"::..__\___/"' :'
               ':::.'::::::_""'     ""_."'     .:
                  '":__/:""            '"_     .|
'@ -split "`r?`n"
while ($true) {
    Show-Banner
    Show-Centred @(
        '+----[ MAIN TERMINAL // A1Z26 ]----+',
        '|  [1] ENCRYPT (words to numbers)  |',
        '|  [2] DECRYPT (numbers to words)  |',
        '|  [3] Cipher Chat                 |',
        '|  [4] COLOUR                      |',
        '|  [5] PASSPHRASE MODE             |',
        '|  [6] SELF DESTRUCT               |',
        '|  [7] HOW TO USE CIPHER CHAT      |',
        '|  [H] HELP                        |',
        '+----------------------------------+'
    )
    $pad = ' ' * [Math]::Max(0, [int][Math]::Floor(([Console]::WindowWidth - 36) / 2))
    $promptRow = $script:screen.Count
    Write-Host ''
    $script:screen.Add('')
    Show-Centred $Art
    $end = [Console]::CursorTop
    [Console]::SetCursorPosition(0, [Math]::Max(0, $end - $Art.Count - 1))
    $choice = Read-Host "${pad}kenzo@decoder> select 1 to 7, or H"
    if ($choice -ne '6') { [Console]::SetCursorPosition(0, $end) }

    if ($choice -eq '6') {
        $script:screen[$promptRow] = "${pad}kenzo@decoder> select 1 to 7, or H: 6"
        Start-SelfDestruct
        exit 0
    }
    if ($choice -eq '4') {
        $pick = Read-Host "${margin}[G]reen, [R]ed or [B]lue"
        $new = @{ g = 'Green'; r = 'Red'; b = 'Blue' }[$pick]
        if ($new) {
            $Host.UI.RawUI.ForegroundColor = $new
            try { Set-Content -LiteralPath $colourFile -Value $new -ErrorAction Stop } catch { }
        }
        continue
    }
    if ($choice -eq '3') { Start-Chat; $null = Read-Host "${margin}Press Enter for the menu"; continue }
    if ($choice -eq '7') { Show-ChatGuide; $null = Read-Host "${margin}Press Enter for the menu"; continue }
    if ($choice -eq 'h') { Show-Help; $null = Read-Host "${margin}Press Enter for the menu"; continue }
    if ($choice -eq '5') { Start-PassMode; $null = Read-Host "${margin}Press Enter for the menu"; continue }
    if ($choice -ne '1' -and $choice -ne '2') { continue }

    $msg = Read-Message "kenzo@decoder> enter message"
    if (-not $msg) { $null = Read-Host "${margin}Press Enter for the menu"; continue }

    if ($choice -eq '1') {
        $result = [regex]::Replace($msg, '[A-Za-z]+|[0-9]+', {
            param($m)
            if ($m.Value -match '^[0-9]') { return '{' + $m.Value + '}' }
            ($m.Value.ToUpperInvariant().ToCharArray() | ForEach-Object { [int]$_ - 64 }) -join '-'
        })
    } elseif ($msg -match '[A-Za-z]') {
        Write-Host "${margin}[!] That has letters in it, so it isn't encoded. Left as it is."
        $result = $msg
    } else {
        $result = [regex]::Replace($msg, '\{([0-9]+)\}|[0-9]+(-[0-9]+)*', {
            param($m)
            if ($m.Groups[1].Success) { return $m.Groups[1].Value }
            ($m.Value -split '-' | ForEach-Object {
                $n = 0
                if ([int]::TryParse($_, [ref]$n) -and $n -ge 1 -and $n -le 26) { [string][char](64 + $n) } else { $_ }
            }) -join ''
        })
    }

    Write-Host ""
    Write-Host "${margin}>> OUTPUT:"
    Write-Block $result
    try {
        Set-Clipboard -Value $result -ErrorAction Stop
        Write-Host "${margin}[+] Copied to clipboard. Ctrl+V to send."
    } catch { }
    $null = Read-Host "${margin}Press Enter for the menu"
}
