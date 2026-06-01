#!/bin/bash
#HİLAL ŞENGÜL
#2420191022
#BTK_1: https://www.btkakademi.gov.tr/portal/certificate/validate?certificateId=0Koh8evnZN
#BTK_2: https://www.btkakademi.gov.tr/portal/certificate/validate?certificatedId=0wmlFmM8Vee
#TECH: https://credsverse.com/credentials/3fd1c14b-dc22-45c5-9c7f-2fcdc9505ec1

# 1. Aşama: Günlüğü zaman damgasıyla başlatma
SISTEM_TARIH=$(date --iso-8601=seconds)
echo "Rapor Olusturma Tarihi: $SISTEM_TARIH" > report.log

# 2. Aşama: Donanım Bilgilerini Sökme (Hocanın İstediği Tüm Detaylar)
echo "=== CPU MARKA MODEL ===" >> report.log
lscpu | grep "Model name" >> report.log

echo "=== BELLEK DETAYLARI (Kapasite-Uretici-Seri) ===" >> report.log
sudo dmidecode -t memory | grep -E "Size|Type|Manufacturer|Part Number|Serial Number" | grep -v "No Asset Tag" >> report.log

echo "=== ANAKART VE UUID VERILERI ===" >> report.log
sudo dmidecode -t baseboard | grep -E "Manufacturer|Product Name|Serial Number" >> report.log
sudo dmidecode -t system | grep "UUID" >> report.log

echo "=== DISK MODEL VE SERI NUMARASI ===" >> report.log
sudo lshw -class disk | grep -E "product|vendor|serial|size" >> report.log

echo "=== FIZIKSEL MAC ADRESI ===" >> report.log
ip link | grep "link/ether" >> report.log


# 3. Aşama: Parola İsteme
echo "Sistem verileri kriptolanacak. Lütfen parolanızı girin:"
read -s GAC_PAROLA
echo ""


# 4. Aşama: MYO+202 Kurallı Parola Kontrolü
echo "$GAC_PAROLA" | grep -q "MYO+202"
if [ $? -ne 0 ]; then
    echo "Hata: Girilen parola MYO+202 ifadesini barındırmıyor!"
    rm -f report.log
    exit 1
fi


# 5. Aşama: GPG ile Kriptolama ve Şifresiz Logu İmha Etme
echo "$GAC_PAROLA" | gpg --batch --yes --passphrase-fd 0 --cipher-algo AES256 -c report.log
rm -f report.log

echo "Kriptolama tamamlandı. 'report.log.gpg' başarıyla üretildi."
