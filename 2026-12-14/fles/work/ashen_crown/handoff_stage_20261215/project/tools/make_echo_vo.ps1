Add-Type -AssemblyName System.Speech
$outDir = Join-Path $PSScriptRoot '..\audio'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$lines = @(
    @{ Name='voice_echo_valdris.wav'; Rate=-1; Text='The bell was still warm when I rang it. I thought my sister was coming home.' },
    @{ Name='voice_echo_greyfen.wav'; Rate=-2; Text='Lysa, I wrote your name in the margin. I could not make myself write the word gone.' },
    @{ Name='voice_echo_cinderwatch.wav'; Rate=-1; Text='They called it a shift book. It was the only place our names had survived.' },
    @{ Name='voice_echo_blackpine.wav'; Rate=-3; Text='If you forget the face, remember the song. It belonged to all of us.' },
    @{ Name='voice_echo_high_crown.wav'; Rate=0; Text='A star vanished the same night my brother’s name left the chart.' },
    @{ Name='voice_echo_westreach.wav'; Rate=-1; Text='I carried forty names under my coat. The manifest called them ballast.' },
    @{ Name='voice_echo_sunmere.wav'; Rate=-2; Text='The wheat grew back. The names did not.' },
    @{ Name='voice_echo_southwatch.wav'; Rate=-3; Text='We ground the tablets to salt. We did not grind the voices from them.' }
)
$synth = [System.Speech.Synthesis.SpeechSynthesizer]::new()
$synth.SelectVoice('Microsoft Zira Desktop')
$synth.Volume = 74
foreach ($line in $lines) {
    $synth.Rate = $line.Rate
    $path = Join-Path $outDir $line.Name
    $synth.SetOutputToWaveFile($path)
    $synth.Speak($line.Text)
    $synth.SetOutputToNull()
}
$synth.Dispose()
