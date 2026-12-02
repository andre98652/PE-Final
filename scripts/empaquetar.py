from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import json

root = Path.cwd()
output = root / 'entrega' / 'Agenda_Academica_Entrega.zip'
folders = ['lib','android','web','test','integration_test','test_driver','scripts','docs']
excluded = {'.gradle','.cxx','build','ephemeral','local.properties'}
files = [root / name for name in ['pubspec.yaml','pubspec.lock','analysis_options.yaml','.metadata','.gitignore','README.md','ejecutar.ps1']]
for folder in folders:
    files.extend(file for file in (root / folder).rglob('*') if file.is_file() and not any(part in excluded for part in file.relative_to(root).parts))
with ZipFile(output,'w',ZIP_DEFLATED,compresslevel=6) as archive:
    for file in files:
        archive.write(file, 'Agenda_Academica/' + file.relative_to(root).as_posix())
    for file in (root/'build/web').rglob('*'):
        if file.is_file():
            archive.write(file,'Agenda_Academica/web_compilada/'+file.relative_to(root/'build/web').as_posix())
    archive.write(root/'entrega/Agenda_Academica.apk','Agenda_Academica/Agenda_Academica.apk')
with ZipFile(output) as archive:
    assert archive.testzip() is None
    names = archive.namelist()
    for required in ['lib/main.dart','pubspec.yaml','docs/PRUEBAS.md','web_compilada/index.html','Agenda_Academica.apk']:
        assert 'Agenda_Academica/'+required in names
    print(json.dumps({'archivo':str(output),'archivos':len(names),'MB':round(output.stat().st_size/1024**2,2)},ensure_ascii=False))
