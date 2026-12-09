# Settings

Since kernel 0.1.160 nothing has to be set. This page is for the fan curve and for switching a default off.

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

## English

### Settings
Since kernel 0.1.160 nothing has to be set: the switches macOS 27 needs are the driver's defaults, and the installer writes none of
them to the boot-args.

- **Fan.** With no fan setting the driver only reads the fan tables and keeps the card's own fan policy. This works on the card whose
  fan tables the driver knows exactly (the tested RX 9070 XT); other cards still need a fan setting.
- **Your own fan curve.** Set it on macOS 26, for example
  `sudo nvram navi48-fan-zero=0 navi48-fan-curve=56:30,66:37,76:46,84:62,90:85` (temperature in °C : fan in %; `navi48-fan-zero=0`
  = the fans always turn). The keeper copies it into the boot-args of the macOS 27 EFI, because macOS 27's kernel cannot read NVRAM at
  start. Change it the same way; it is copied again.
- **Switching a default off.** A boot-args entry of the same name wins, e.g. `navi48-nativeboot=0`.

## Türkçe

### Ayarlar
Çekirdek 0.1.160'tan beri hiçbir ayar gerekmez: macOS 27'nin ihtiyaç duyduğu anahtarlar sürücünün varsayılanıdır ve kurucu
boot-args'a anahtar yazmaz.

- **Fan.** Fan ayarı yoksa sürücü fan tablolarını yalnızca okur ve kartın kendi fan düzenini korur. Bu, sürücünün fan tablolarını
  tam tanıdığı kartta (denenen RX 9070 XT) çalışır; diğer kartlarda fan ayarı hâlâ gerekir.
- **Kendi fan eğriniz.** macOS 26'da ayarlayın, örneğin
  `sudo nvram navi48-fan-zero=0 navi48-fan-curve=56:30,66:37,76:46,84:62,90:85` (sıcaklık °C : fan %; `navi48-fan-zero=0` = fanlar
  hep döner). macOS 27 çekirdeği açılışta NVRAM'ı okuyamadığı için bekçi bu ayarı macOS 27 EFI'sindeki boot-args'a kopyalar.
  Değiştirirseniz yeniden kopyalanır.
- **Bir varsayılanı kapatmak.** Aynı adlı boot-args girdisi önceliklidir, ör. `navi48-nativeboot=0`.

## 中文

### 设置
自内核 0.1.160 起无需任何设置：macOS 27 所需的开关是驱动的默认值，安装程序不再向 boot-args 写入开关。

- **风扇。** 没有风扇设置时，驱动只读取风扇表并保留显卡自身的风扇策略。这适用于驱动完全识别其风扇表的显卡（已测试的
  RX 9070 XT）；其他显卡仍需风扇设置。
- **自定义风扇曲线。** 在 macOS 26 上设置，例如
  `sudo nvram navi48-fan-zero=0 navi48-fan-curve=56:30,66:37,76:46,84:62,90:85`（温度 °C : 风扇 %；`navi48-fan-zero=0` = 风扇始终转动）。
  macOS 27 内核启动时读不到 NVRAM，所以守护程序会把它复制到 macOS 27 EFI 的 boot-args；修改后会再次复制。
- **关闭某个默认值。** 同名的 boot-args 条目优先，例如 `navi48-nativeboot=0`。
