<p align="center"><a href="README.md"><img src="assets/monthflow/lang-en-active.svg" alt="English"></a> <a href="README.pt-BR.md"><img src="assets/monthflow/lang-pt.svg" alt="Português"></a></p>

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/monthflow/header-dark.svg"><img src="assets/monthflow/header-light.svg" alt="MonthFlow" width="100%"></picture></p>

<p align="center"><strong>Organize the months of the year in a few clicks.</strong></p>
<p align="center">Create and standardize monthly folders for your documents on Windows.</p>

<p align="center"><img src="assets/monthflow/windows.svg" alt="Windows" height="28">　<strong>Batch · PowerShell · Windows Forms</strong></p>

## ✨ Features

<table width="100%">
<tr><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/calendar.svg" alt="" width="43"><br><strong>12 months</strong><br>Creates missing months.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/folder.svg" alt="" width="43"><br><strong>Destination folder</strong><br>Create or reuse a folder.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td></tr>
<tr><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/standard.svg" alt="" width="43"><br><strong>Optional standardization</strong><br>Adjusts existing month names.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td><td width="50%" align="center" valign="middle"><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"><br><img src="assets/monthflow/protect.svg" alt="" width="43"><br><strong>Conflict reporting</strong><br>Reports duplicate months.<br><img src="assets/monthflow/card-width.svg" alt="" width="400" height="1"></td></tr>
</table>

## What it does

- Creates folders from `01 - January` through `12 - December`.
- Lets you choose the base folder and the name of the folder that will contain the months.
- Reuses an existing folder when the informed name matches it.
- Optionally standardizes existing names, such as changing `JANUARY` to `01 - January`.
- Displays operation results and reports any conflicts found.

## How to use it

1. Run the `.bat` file and keep the terminal open while using the tool.
2. Click **Select...** and choose the base folder.
3. Enter the name of the folder that will contain the months.
4. To rename existing month folders, check **Standardize existing months**.
5. Click the create/organize button and review the result.

### Example: organizing an existing folder

Imagine that you have a folder called `2026` inside `Documents` and want to organize the months in it:

- Select the `Documents` folder.
- Enter `2026` in the name field.
- Check **Standardize existing months** if you want to adjust the names of month folders that are already there.
- Click the create/organize button.

The program will create missing months inside `Documents\\2026` and standardize recognized names if the option is enabled.

If the `2026` folder does not exist yet, it will be created.

<details>
<summary><strong>Notes</strong></summary>

- The program only operates on month folders directly inside the destination folder.
- Files inside the month folders remain in their respective folders.
- If more than one recognized folder exists for the same month, the program reports the conflict and leaves that month unchanged.
- The program does not rename the main folder or merge duplicate folders.

</details>

<details>
<summary><strong>Technologies</strong></summary>

Batch and Windows PowerShell, with a Windows Forms interface.

</details>

<details>
<summary><strong>Development</strong></summary>

The project meets the need that motivated its creation. Improvements and new features may be added in the future.


> The executable must be rebuilt from the updated source before release. / O executável precisa ser recriado a partir do código atualizado antes da publicação.

</details>