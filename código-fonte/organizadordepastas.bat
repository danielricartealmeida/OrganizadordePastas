@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Organizador de Pastas
set "ORGANIZADOR_SELF=%~f0"
echo Abrindo o Organizador de Pastas...
powershell.exe -NoLogo -NoProfile -STA -Command "try { $ErrorActionPreference='Stop'; $raw=[IO.File]::ReadAllText($env:ORGANIZADOR_SELF,[Text.Encoding]::UTF8); & ([scriptblock]::Create(($raw -split '(?m)^# POWERSHELL-BEGIN\r?$',2)[1])) } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 (
    echo Erro ao concluir. Confira a mensagem acima.
    pause
    exit /b 1
)
exit /b 0
# POWERSHELL-BEGIN
# Arquivo unico: Batch abre a interface em Windows PowerShell.
# Atua apenas nos filhos imediatos da pasta de destino.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$months = @('Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro')

function ConvertTo-MonthKey([string]$Text) {
    $decomposed = $Text.Normalize([Text.NormalizationForm]::FormD)
    return ([regex]::Replace($decomposed, '\p{Mn}', '')).Trim().ToLowerInvariant()
}

function Get-MonthNumber([string]$Name) {
    $key = ConvertTo-MonthKey $Name
    for ($n = 1; $n -le 12; $n++) {
        $word = [regex]::Escape((ConvertTo-MonthKey $months[$n - 1]))
        # Aceita Janeiro, JANEIRO, 1 - Janeiro, 01 - Janeiro e 01_Janeiro.
        # Exige o nome inteiro e um prefixo numerico compativel com o mes.
        if ($key -match ('^(?:0?' + $n + '[\s._-]+)?' + $word + '$')) {
            return $n
        }
    }
    return 0
}

function Get-TargetPath([string]$Parent, [string]$Name) {
    if ([string]::IsNullOrWhiteSpace($Parent) -or
        -not [IO.Directory]::Exists($Parent)) {
        throw 'Selecione uma pasta-base existente.'
    }
    if ([string]::IsNullOrWhiteSpace($Name) -or $Name -in @('.', '..') -or
        $Name.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0 -or
        $Name -match '[. ]$' -or
        $Name -match '^(?i:CON|PRN|AUX|NUL|COM[1-9¹²³]|LPT[1-9¹²³])(?:\.|$)') {
        throw 'Digite um nome de pasta válido, sem barras, caracteres proibidos ou ponto/espaço no final.'
    }
    $target = [IO.Path]::Combine([IO.Path]::GetFullPath($Parent), $Name)
    if (Test-Path -LiteralPath $target) {
        $item = Get-Item -LiteralPath $target -Force
        if (-not $item.PSIsContainer) { throw 'Já existe um arquivo com esse nome no destino.' }
        # OneDrive tambem usa ReparsePoint. Bloqueia apenas links/juncoes reais.
        if ($item.LinkType -in @('SymbolicLink', 'Junction')) {
            throw 'A pasta de destino é um link ou uma junção. Escolha a pasta real.'
        }
    }
    return $target
}

function Invoke-MonthOrganization([string]$Target, [bool]$RenameExisting) {
    # Le a pasta inteira antes de fazer alteracoes; nunca percorre outras pastas.
    $entries = @()
    if ([IO.Directory]::Exists($Target)) {
        $entries = @(Get-ChildItem -LiteralPath $Target -Force)
    }
    $plan = @()
    for ($n = 1; $n -le 12; $n++) {
        $standard = '{0:00} - {1}' -f $n, $months[$n - 1]
        $destination = [IO.Path]::Combine($Target, $standard)
        $action = 'Create'
        $source = $null
        $reason = ''
        $exact = @($entries | Where-Object { $_.Name -ieq $standard })
        $candidates = @($entries | Where-Object {
            $_.PSIsContainer -and (Get-MonthNumber $_.Name) -eq $n
        })

        if ($RenameExisting -and $candidates.Count -gt 1) {
            $action = 'Skip'
            $reason = 'Mais de uma pasta para esse mês: ' + (($candidates.Name) -join ', ')
        } elseif ($exact.Count -gt 0 -and -not $exact[0].PSIsContainer) {
            $action = 'Skip'
            $reason = 'Já existe um arquivo com o nome do mês.'
        } elseif ($RenameExisting -and $candidates.Count -eq 1) {
            $source = $candidates[0]
            if ($source.LinkType -in @('SymbolicLink', 'Junction')) {
                $action = 'Skip'
                $reason = 'A pasta é um link ou uma junção.'
            } elseif ($source.Name -ceq $standard) {
                $action = 'Exists'
            } else {
                $action = 'Rename'
            }
        } elseif ($exact.Count -gt 0) {
            $action = 'Exists'
        }
        $plan += [pscustomobject]@{
            Action = $action; Name = $standard; Path = $destination
            Source = $source; Reason = $reason
        }
    }

    [void][IO.Directory]::CreateDirectory($Target)
    $lines = New-Object 'System.Collections.Generic.List[string]'
    $lines.Add('Destino: ' + $Target)
    $lines.Add('')
    $created = 0; $renamed = 0; $existing = 0; $warnings = 0
    foreach ($step in $plan) {
        try {
            switch ($step.Action) {
                'Create' {
                    [void][IO.Directory]::CreateDirectory($step.Path)
                    $created++
                    $lines.Add('[CRIADA] ' + $step.Name)
                }
                'Rename' {
                    Rename-Item -LiteralPath $step.Source.FullName -NewName $step.Name -ErrorAction Stop
                    $renamed++
                    $lines.Add('[RENOMEADA] ' + $step.Source.Name + ' -> ' + $step.Name)
                }
                'Exists' {
                    $existing++
                    $lines.Add('[JÁ EXISTE] ' + $step.Name)
                }
                'Skip' {
                    $warnings++
                    $lines.Add('[AVISO] ' + $step.Name + ': ' + $step.Reason + ' Nenhuma alteração nesse mês.')
                }
            }
        } catch {
            $warnings++
            $lines.Add('[ERRO] ' + $step.Name + ': ' + $_.Exception.Message)
        }
    }
    $lines.Add('')
    $lines.Add(('Criadas: {0} | Renomeadas: {1} | Já existentes: {2} | Avisos/erros: {3}' -f
        $created, $renamed, $existing, $warnings))
    return [pscustomobject]@{ Text = ($lines -join "`r`n"); Warnings = $warnings }
}

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Organizador de Pastas - v1.1'
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$form.AutoScaleMode = 'Dpi'
$form.AutoScaleDimensions = New-Object System.Drawing.SizeF(96, 96)
$form.ClientSize = New-Object System.Drawing.Size(620, 450)
$form.MinimumSize = New-Object System.Drawing.Size(540, 420)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'Sizable'
$form.MaximizeBox = $true

$intro = New-Object System.Windows.Forms.Label
$intro.Location = New-Object System.Drawing.Point(16, 12)
$intro.Size = New-Object System.Drawing.Size(588, 34)
$intro.Anchor = 'Top, Left, Right'
$intro.Text = "Selecione a pasta-base e informe o nome da pasta que receberá os 12 meses. Se ela já existir, será reutilizada."
$form.Controls.Add($intro)

$baseLabel = New-Object System.Windows.Forms.Label
$baseLabel.Location = New-Object System.Drawing.Point(16, 52)
$baseLabel.AutoSize = $true
$baseLabel.Text = '1. Pasta-base'
$form.Controls.Add($baseLabel)

$baseBox = New-Object System.Windows.Forms.TextBox
$baseBox.Location = New-Object System.Drawing.Point(16, 73)
$baseBox.Size = New-Object System.Drawing.Size(478, 25)
$baseBox.Anchor = 'Top, Left, Right'
$form.Controls.Add($baseBox)

$browse = New-Object System.Windows.Forms.Button
$browse.Location = New-Object System.Drawing.Point(504, 71)
$browse.Size = New-Object System.Drawing.Size(100, 27)
$browse.Anchor = 'Top, Right'
$browse.Text = 'Selecionar...'
$form.Controls.Add($browse)
$browse.Add_Click({
    $picker = New-Object System.Windows.Forms.FolderBrowserDialog
    try {
        $picker.Description = 'Selecione a pasta que receberá a subpasta com os meses.'
        $picker.ShowNewFolderButton = $false
        if ([IO.Directory]::Exists($baseBox.Text)) { $picker.SelectedPath = $baseBox.Text }
        if ($picker.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
            $baseBox.Text = $picker.SelectedPath
        }
    } finally { $picker.Dispose() }
})

$nameLabel = New-Object System.Windows.Forms.Label
$nameLabel.Location = New-Object System.Drawing.Point(16, 109)
$nameLabel.AutoSize = $true
$nameLabel.Text = '2. Nome da pasta nova ou existente'
$form.Controls.Add($nameLabel)

$nameBox = New-Object System.Windows.Forms.TextBox
$nameBox.Location = New-Object System.Drawing.Point(16, 130)
$nameBox.Size = New-Object System.Drawing.Size(588, 25)
$nameBox.Anchor = 'Top, Left, Right'
$form.Controls.Add($nameBox)

$renameBox = New-Object System.Windows.Forms.CheckBox
$renameBox.Location = New-Object System.Drawing.Point(16, 166)
$renameBox.Size = New-Object System.Drawing.Size(588, 26)
$renameBox.Anchor = 'Top, Left, Right'
$renameBox.Text = 'Padronizar meses existentes (ex: JANEIRO -> 01 - Janeiro)'
$renameBox.Checked = $false
$form.Controls.Add($renameBox)

$scope = New-Object System.Windows.Forms.Label
$scope.Location = New-Object System.Drawing.Point(16, 197)
$scope.Size = New-Object System.Drawing.Size(588, 24)
$scope.Anchor = 'Top, Left, Right'
$scope.Text = 'Ao marcar a caixa, fará com que altere só os meses do destino. Pastas duplicadas geram um aviso.'
$form.Controls.Add($scope)

$preview = New-Object System.Windows.Forms.TextBox
$preview.Location = New-Object System.Drawing.Point(16, 225)
$preview.Size = New-Object System.Drawing.Size(588, 25)
$preview.Anchor = 'Top, Left, Right'
$preview.ReadOnly = $true
$form.Controls.Add($preview)
$updatePreview = {
    if ($baseBox.Text -and $nameBox.Text) {
        $preview.Text = 'Destino: ' + $baseBox.Text.TrimEnd('\') + '\' + $nameBox.Text
    } else { $preview.Text = 'Destino: selecione a pasta-base e informe um nome.' }
}
$baseBox.Add_TextChanged($updatePreview)
$nameBox.Add_TextChanged($updatePreview)
& $updatePreview

$run = New-Object System.Windows.Forms.Button
$run.Location = New-Object System.Drawing.Point(16, 260)
$run.Size = New-Object System.Drawing.Size(180, 32)
$run.Text = 'Crie/Organize'
$form.Controls.Add($run)
$form.AcceptButton = $run

$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Location = New-Object System.Drawing.Point(16, 304)
$statusLabel.Size = New-Object System.Drawing.Size(588, 22)
$statusLabel.Anchor = 'Top, Left, Right'
$statusLabel.Text = 'Pronto para começar.'
$form.Controls.Add($statusLabel)

$log = New-Object System.Windows.Forms.TextBox
$log.Location = New-Object System.Drawing.Point(16, 332)
$log.Size = New-Object System.Drawing.Size(588, 102)
$log.Anchor = 'Top, Bottom, Left, Right'
$log.Multiline = $true
$log.ReadOnly = $true
$log.ScrollBars = 'Both'
$log.WordWrap = $false
$form.Controls.Add($log)

$run.Add_Click({
    $run.Enabled = $false
    $form.UseWaitCursor = $true
    $statusLabel.Text = 'Processando...'
    $log.Clear()
    $form.Refresh()
    try {
        $target = Get-TargetPath -Parent $baseBox.Text -Name $nameBox.Text
        $result = Invoke-MonthOrganization -Target $target -RenameExisting $renameBox.Checked
        $log.Text = $result.Text
        if ($result.Warnings -gt 0) {
            $statusLabel.Text = 'Concluído com avisos/erros. Confira o resultado.'
        } else { $statusLabel.Text = 'Concluído! Os 12 meses estão organizados.' }
    } catch {
        $statusLabel.Text = 'Operação interrompida. Confira o resultado.'
        $log.Text = $_.Exception.Message
    } finally {
        $run.Enabled = $true
        $form.UseWaitCursor = $false
    }
})

# Tema visual independente da organizacao das pastas.
$themeState = [pscustomobject]@{ Dark = $false; NativeAvailable = $false }
try {
    if (-not ('OrganizerThemeNative' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class OrganizerThemeNative {
    [DllImport("dwmapi.dll")]
    public static extern int DwmSetWindowAttribute(
        IntPtr hwnd, int attribute, ref int value, int size);
}
'@
    }
    $themeState.NativeAvailable = $true
} catch {
    # A barra de titulo pode manter o tema do Windows em sistemas antigos.
}

$themeButton = New-Object System.Windows.Forms.Button
$themeButton.Location = New-Object System.Drawing.Point(454, 260)
$themeButton.Size = New-Object System.Drawing.Size(150, 32)
$themeButton.Anchor = 'Top, Right'
$themeButton.AccessibleName = 'Alternar entre modo claro e modo escuro'
$form.Controls.Add($themeButton)

function Set-OrganizerTheme([bool]$Dark) {
    $themeState.Dark = $Dark
    if ($Dark) {
        $palette = @{
            Background = '#1E1E1E'; Foreground = '#F3F4F6'
            Field = '#292929'; ReadOnly = '#242424'
            Button = '#333333'; Border = '#646464'
            Hover = '#454545'; Pressed = '#525252'; Muted = '#C8CDD3'
        }
    } else {
        $palette = @{
            Background = '#F5F6F8'; Foreground = '#202124'
            Field = '#FFFFFF'; ReadOnly = '#ECEFF3'
            Button = '#FFFFFF'; Border = '#9CA3AF'
            Hover = '#E5E7EB'; Pressed = '#D1D5DB'; Muted = '#4B5563'
        }
    }
    $colors = @{}
    foreach ($key in $palette.Keys) {
        $colors[$key] = [Drawing.ColorTranslator]::FromHtml($palette[$key])
    }
    $form.SuspendLayout()
    try {
        $form.BackColor = $colors.Background
        $form.ForeColor = $colors.Foreground
        foreach ($control in $form.Controls) {
            $control.ForeColor = $colors.Foreground
            $control.BackColor = $colors.Background
            if ($control -is [System.Windows.Forms.TextBox]) {
                $control.BorderStyle = 'FixedSingle'
                if ($control.ReadOnly) { $control.BackColor = $colors.ReadOnly }
                else { $control.BackColor = $colors.Field }
            } elseif ($control -is [System.Windows.Forms.Button]) {
                $control.FlatStyle = 'Flat'
                $control.UseVisualStyleBackColor = $false
                $control.BackColor = $colors.Button
                $control.FlatAppearance.BorderSize = 1
                $control.FlatAppearance.BorderColor = $colors.Border
                $control.FlatAppearance.MouseOverBackColor = $colors.Hover
                $control.FlatAppearance.MouseDownBackColor = $colors.Pressed
            } elseif ($control -is [System.Windows.Forms.CheckBox]) {
                $control.UseVisualStyleBackColor = $false
                $control.FlatStyle = 'Flat'
            }
        }
        $scope.ForeColor = $colors.Muted
        $run.BackColor = [Drawing.ColorTranslator]::FromHtml('#2563EB')
        $run.ForeColor = [Drawing.Color]::White
        $run.FlatAppearance.BorderColor = $run.BackColor
        $run.FlatAppearance.MouseOverBackColor = [Drawing.ColorTranslator]::FromHtml('#1D4ED8')
        $run.FlatAppearance.MouseDownBackColor = [Drawing.ColorTranslator]::FromHtml('#1E40AF')
        if ($Dark) { $themeButton.Text = 'Modo claro' }
        else { $themeButton.Text = 'Modo escuro' }
        if ($form.IsHandleCreated -and $themeState.NativeAvailable) {
            try {
                $darkTitle = [int]$Dark
                [void][OrganizerThemeNative]::DwmSetWindowAttribute(
                    $form.Handle, 20, [ref]$darkTitle, 4)
            } catch {
                # Nao interrompe a interface se a API nao estiver disponivel.
            }
        }
    } finally {
        $form.ResumeLayout($true)
        $form.Invalidate($true)
    }
}
$themeButton.Add_Click({ Set-OrganizerTheme -Dark (-not $themeState.Dark) })
$form.Add_HandleCreated({ Set-OrganizerTheme -Dark $themeState.Dark })
Set-OrganizerTheme -Dark $false

$form.Add_Shown({
    # Mantem a janela inicial dentro da area util, inclusive com escala de tela.
    $area = [System.Windows.Forms.Screen]::FromControl($form).WorkingArea
    $form.Width = [Math]::Min($form.Width, [int]($area.Width * 0.90))
    $form.Height = [Math]::Min($form.Height, [int]($area.Height * 0.90))
    $form.Left = $area.Left + [int](($area.Width - $form.Width) / 2)
    $form.Top = $area.Top + [int](($area.Height - $form.Height) / 2)
})
try { [void]$form.ShowDialog() } finally { $form.Dispose() }
