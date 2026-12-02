Option Explicit

' Mantenha este arquivo ao lado do Organizador.bat.
' Se o Batch tiver outro nome, altere apenas a linha abaixo.
Const BATCH_NAME = "organizadordepastas.bat"

Dim shell, fso, batchPath, q, command
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
batchPath = fso.BuildPath(fso.GetParentFolderName(WScript.ScriptFullName), BATCH_NAME)

If Not fso.FileExists(batchPath) Then
    MsgBox "Arquivo nao encontrado:" & vbCrLf & batchPath & vbCrLf & vbCrLf & _
        "Coloque os dois arquivos na mesma pasta ou ajuste BATCH_NAME neste arquivo.", _
        vbExclamation, "Organizador de Pastas"
    WScript.Quit 1
End If

shell.CurrentDirectory = fso.GetParentFolderName(batchPath)
q = Chr(34)
command = q & shell.ExpandEnvironmentStrings("%ComSpec%") & q & _
    " /d /c " & q & q & batchPath & q & q

On Error Resume Next
shell.Run command, 0, True
If Err.Number <> 0 Then
    MsgBox "Nao foi possivel abrir o organizador:" & vbCrLf & Err.Description, _
        vbExclamation, "Organizador de Pastas"
    WScript.Quit 1
End If
