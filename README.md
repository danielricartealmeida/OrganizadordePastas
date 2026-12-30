<p align="left">
  <a href="README.md"><img src="assets/english-badge.png" alt="English"></a>
  <a href="README.pt-BR.md"><img src="assets/portuguese-badge.png" alt="Português"></a>
</p>

# Folder Organizer

Folder Organizer was created to address the recurring need to create folders for files generated throughout the year, such as cash-register records, invoice PDFs and document images.

To simplify this repetitive task, I developed this tool with assistance from ChatGPT.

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

## Notes

- The program only operates on month folders directly inside the destination folder.
- Files inside the month folders remain in their respective folders.
- If more than one recognized folder exists for the same month, the program reports the conflict and leaves that month unchanged.
- The program does not rename the main folder or merge duplicate folders.

## Technologies

Batch and Windows PowerShell, with a Windows Forms interface.

## Development

The project meets the need that motivated its creation. Improvements and new features may be added in the future.


> The executable must be rebuilt from the updated source before release. / O executável precisa ser recriado a partir do código atualizado antes da publicação.
