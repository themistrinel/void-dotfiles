# helium — void-packages template

## Usar localmente

```sh
git clone --depth=1 https://github.com/void-linux/void-packages ~/void-packages
cd ~/void-packages
./xbps-src binary-bootstrap

# Copiar o template
cp -r ~/.dotfiles/void-packages/helium srcpkgs/helium

# Buildar e instalar
./xbps-src pkg helium
xi helium
```

## Atualizar versão

Edite `template` e atualize `version` e `checksum`:

```sh
# Calcular novo checksum
curl -sL https://github.com/imputnet/helium-linux/releases/download/VERSAO/helium-VERSAO-x86_64_linux.tar.xz | sha256sum
```
