# Hooks de seguridad de StockEasy

El equipo eligió la opción de seguridad del bloque avanzado. Los dos controles se ejecutan en la computadora de quien trabaja con Git. Protegen tanto los cambios escritos a mano como los generados por un agente.

| Control | Qué revisa | Cuándo interrumpe la operación |
| --- | --- | --- |
| [pre-commit](../.githooks/pre-commit) | Los nombres de los archivos preparados para el commit, incluso si se agregaron a la fuerza. | Si encuentra un archivo `.env` o `.env.*` en cualquier carpeta. Admite la plantilla `.env.example` y permite eliminar archivos del control de versiones. |
| [pre-push](../.githooks/pre-push) | Cada rama de destino del envío. | Si alguna apunta a `refs/heads/main`, aunque la rama local tenga otro nombre. Se cancela todo el envío. |

## Probar y activar desde PowerShell

Revisa los dos controles antes de activarlos. En la raíz de tu copia de StockEasy, ejecuta el siguiente comando con Git para Windows.

```powershell
git -c 'alias.probar-hooks=!sh tool/probar_hooks.sh' probar-hooks --activar
```

El comando define un alias de una sola ejecución para usar el intérprete de Git. El [script de prueba](../tool/probar_hooks.sh) prepara dos repositorios temporales y usa datos ficticios. Uno representa el equipo de desarrollo y el otro sirve de destino local. Solo se permite el transporte de archivos locales. Al terminar, se eliminan ambas copias.

Con `--activar`, después de las siete pruebas se configura `core.hooksPath` en esta copia del proyecto. Si hay una ruta diferente o hooks previos en la carpeta predeterminada, el script se detiene y conserva la configuración. Cada integrante debe activar los controles en su propia copia. Para comprobar la ruta usa `git config --get core.hooksPath`. Si el script creó esa configuración, puedes retirarla con `git config --local --unset core.hooksPath`.

## Demostración para la defensa

Para repetir solo las pruebas, ejecuta el mismo comando sin `--activar`.

```powershell
git -c 'alias.probar-hooks=!sh tool/probar_hooks.sh' probar-hooks
```

La [evidencia de ejecución](../evidencias/hooks_git.txt) muestra qué ocurría antes de instalar cada control y el resultado final. El script verifica tanto el mensaje del hook como el estado de Git. Un fallo de otro tipo, como una identidad de Git ausente, invalidaría la prueba. El [flujo de CI](../.github/workflows/ci.yml) también ejecuta el script al revisar cambios.

Para explicar el segundo control, imagina que estás en la rama `trabajo` y por error eliges `main` como destino. Git entrega al hook los nombres de origen y destino. El script comprueba el destino y devuelve un código de error antes de transferir los cambios. La prueba reproduce ese caso en el repositorio temporal.

## Alcance

El primer control revisa nombres de archivo. Una clave pegada dentro de otro archivo, incluso en la plantilla, puede pasar inadvertida. Hay que revisar el contenido preparado para cada commit. Los hooks son locales y se pueden omitir. Se mantiene la protección de `main` en GitHub, con revisión y CI antes de integrar. Estas pruebas verifican los controles de Git y la aplicación se prueba por separado.

Fuentes de Git sobre [eventos y códigos de salida](https://git-scm.com/docs/githooks), [configuración local](https://git-scm.com/docs/git-config#Documentation/git-config.txt-corehooksPath) y [cambios preparados](https://git-scm.com/docs/git-diff).
