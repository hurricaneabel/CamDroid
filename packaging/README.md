# CamDroid packaging — v0.6.0

Esta etapa muda somente o branding e o empacotamento. O caminho Camera2/Samsung que foi validado em 60 FPS permanece intacto.

## Nome publico

O produto passa a ser exibido como **CamDroid** no Android e no host Windows. A fonte atual de audio no OBS passa a se chamar **CamDroid Audio**.

Por seguranca, o `applicationId`/namespace Android continua `com.wificamobs.app`. Essa identificacao interna nao aparece para o usuario e foi mantida para nao introduzir uma variavel desnecessaria no pipeline Samsung 60 FPS ja validado.

Da mesma forma, o ID interno da fonte OBS e o magic do protocolo local permanecem os mesmos para manter compatibilidade com cenas OBS e com o Audio Bridge existente.

## Android

No PowerShell, na raiz do repositorio:

```powershell
.\packaging\build_android_package.ps1 -Clean
```

Saida:

```text
release\CamDroid-Android-v0.6.0-debug.apk
```

O APK debug e instalavel e adequado ao nosso ciclo atual de testes. A assinatura release definitiva deve ser criada somente antes da distribuicao publica.

## Windows

```powershell
.\packaging\build_windows_package.ps1 -Clean -RebuildPlugin
```

Saida:

```text
release\CamDroid-Windows-v0.6.0-portable.zip
```

O ZIP final contem o host PyInstaller e `camdroid-audio.dll`; o usuario final nao precisa instalar Python, CMake ou Visual Studio.
