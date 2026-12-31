# openwrt-amneziawg-autorestore
Автоподъём AmneziaWG VPN на OpenWrt после перезагрузки: ожидание WAN, NTP и повторы ifup
# Автоподъём AmneziaWG VPN после перезагрузки роутера (OpenWrt)

Скрипт для роутеров на OpenWrt (проверено на Jeton Tech AX3000 Air, OpenWrt 22.03.6),
который автоматически поднимает VPN-интерфейс AmneziaWG после включения питания,
перезагрузки или восстановления связи с провайдером.

## Установка

1. Скопируйте файл `amnezia-vpn-restore.sh` на роутер:

```sh
scp amnezia-vpn-restore.sh admin@192.168.131.1:/etc/amnezia-vpn-restore.sh
ssh admin@192.168.131.1 "chmod +x /etc/amnezia-vpn-restore.sh"
Для входа в роутер по ssh вместо admin может быть root. все зависит от того как вы входите в роутер по ssh
Что делает скрипт

Находит VPN-интерфейс (proto amneziawg) автоматически по конфигу UCI.
Ждёт подъёма WAN до 5 минут (провайдер после аварии оживает не мгновенно).
Ждёт синхронизацию времени по NTP до 5 минут (нужна для handshake WireGuard).
Делает до 10 попыток ifup с интервалом 20 секунд — это лечит гонку «Interface not found» на старте, когда hotplug срабатывает раньше загрузки конфига.
Защита от параллельного запуска через lock-каталог в /tmp.
