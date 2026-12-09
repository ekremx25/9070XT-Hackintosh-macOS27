# Liberator updates

What happens when NullMoth Liberator is updated, on macOS 27 and on macOS 26. Checked with Beta 8 → Beta 9 and Beta 9 → Beta 10 (Beta 10 changes only Liberator's a2x interpreter; its OpenCore settings are the same as Beta 9's). For Beta 10 prefer the update from macOS 26: Beta 10's **Install** in the Liberator app on macOS 27 also renews the EFI startup files, which was not tried with this package (the helper's repair after an update on macOS 27 was checked with Beta 8 → Beta 9).

**[English](#english) · [Türkçe](#türkçe) · [中文](#中文)**

## English

### Liberator updates (e.g. Beta 8 → Beta 9)
Just update Liberator; nothing else to do.

- **On macOS 27** (Liberator's own app → Install → restart): the update replaces the kernel collection and with it the RDNA4 driver.
  At the next boot the RDNA4 helper (`com.rdna4.fix27`) links the driver in again and **restarts the Mac once by itself**. The screen
  may stay dark until then; pick macOS 27 in the boot menu if it shows. macOS 26 is not needed for this. Log:
  `/Library/Logs/RDNA4-fix27.log`.
- **On macOS 26**: when a new Liberator is out, a window asks **Update?** One click downloads it from Liberator's GitHub release,
  checks it and installs it on macOS 27 together with the driver (no password, no file to pick). An update that changes the OpenCore
  setup or the macOS 27 build is refused with a note: that one needs a new package from this repo.
- After booting macOS 26, leave it on for a minute before restarting into macOS 27 (its boot guard must verify the boot).

If macOS 27 itself was updated to another build, nothing is changed and you are told: that build needs a new package from this repo.
Keeper off: `sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`.

## Türkçe

### Liberator güncellemesi (ör. Beta 8 → Beta 9)
Sadece Liberator'ı güncelleyin; başka bir şey yapmanız gerekmez.

- **macOS 27'de** (Liberator uygulaması → Install → yeniden başlat): güncelleme çekirdek koleksiyonunu değiştirir ve RDNA4 sürücüsü
  düşer. Sonraki açılışta RDNA4 yardımcısı (`com.rdna4.fix27`) sürücüyü yeniden bağlar ve **bilgisayarı kendiliğinden bir kez
  yeniden başlatır**. O ana kadar ekran karanlık kalabilir; açılış menüsü gelirse macOS 27'yi seçin. Bunun için macOS 26 gerekmez.
  Kayıt: `/Library/Logs/RDNA4-fix27.log`.
- **macOS 26'da**: yeni Liberator çıkınca bir pencere **Güncelle?** diye sorar. Tek tık Liberator'ın GitHub sürümünden indirir,
  doğrular ve sürücüyle birlikte macOS 27'ye kurar (parola ve dosya seçimi yok). OpenCore ayarlarını veya macOS 27 sürümünü
  değiştiren bir güncelleme kurulmaz ve uyarı verilir: onun için bu depodan yeni paket gerekir.
- macOS 26'yı açtıktan sonra macOS 27'ye geçmeden önce 1 dakika bekleyin (açılış bekçisi açılışı doğrulamalı).

macOS 27'nin kendisi başka bir sürüme güncellendiyse hiçbir şey değişmez ve uyarı verilir: o sürüm için bu depodan yeni paket gerekir.
Bekçiyi kapatmak: `sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`.

## 中文

### Liberator 更新（例如 Beta 8 → Beta 9）
只需更新 Liberator，无需其他操作。

- **在 macOS 27 上**（Liberator 应用 → Install → 重启）：更新会替换内核集合，RDNA4 驱动随之丢失。下次启动时 RDNA4 助手
  （`com.rdna4.fix27`）会重新链接驱动并**自动重启一次**。在此之前屏幕可能是黑的；如出现启动菜单请选择 macOS 27。不需要 macOS 26。
  日志：`/Library/Logs/RDNA4-fix27.log`。
- **在 macOS 26 上**：有新的 Liberator 时会弹出窗口询问 **Update?**，点一下即可下载、校验并连同驱动一起安装到 macOS 27。
  会改变 OpenCore 设置或 macOS 27 版本的更新会被拒绝并提示：需要本仓库的新包。
- 启动 macOS 26 后请等待一分钟再重启进入 macOS 27。

如果 macOS 27 本身被更新到其他版本，不会做任何更改并给出提示：该版本需要本仓库的新包。
关闭守护程序：`sudo touch "/Library/Application Support/RDNA4-27/keeper-off"`。
