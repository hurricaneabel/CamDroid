CamDroid Windows v0.6.0
=======================

Este pacote e portatil e auto-contido para o usuario final.
Ele inclui o CamDroid Host empacotado com seu runtime e o plugin CamDroid Audio do OBS.

INSTALAR
1. Feche o OBS Studio.
2. Clique com o botao direito em Install-CamDroid.ps1 e execute com PowerShell.
   O script solicitara permissao de administrador porque instala o plugin em ProgramData.
3. Abra CamDroid pelo Menu Iniciar.
4. No OBS: Fontes -> + -> CamDroid Audio.

USO
- No Android, inicie o CamDroid e habilite o microfone.
- No host Windows, conecte ao endereco RTSP exibido pelo celular.
- Deixe "Enviar OBS: ON" e "Monitor PC: OFF" para evitar microfonia.

REMOVER
Execute Uninstall-CamDroid.ps1.

OBSERVACAO
CMake, Visual Studio, Python e PyAV sao necessarios apenas na maquina de desenvolvimento
para gerar este pacote. Eles nao precisam ser instalados pelo usuario final.
