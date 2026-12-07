%% EE456 Sayisal Isaret Isleme - Konu 12: Katsayi Nicelendirmesinin Filtreye Etkisi
clear; clc; close all;

%% 1. MADDE: Dar bantli, yuksek dereceli bir eliptik IIR filtre tasarimi
fs = 8000;              % Ornekleme frekansi (Hz) - Gruba gore degistirilecek
fc = 400;               % Kesim frekansi (Hz) - Dar bant icin dusuk secildi
Wn = fc / (fs/2);       % Normalize kesim frekansi (0 ile 1 arasi)

N = 8;                  % Filtre derecesi (Yuksek derece: 6, 8 veya 10 secilebilir)
Rp = 1;                 % Gecirme bandi dalgalanmasi (dB)
Rs = 60;                % Durdurma bandi zayiflamasi (dB)

% Doğrudan Form (Direct Form - Transfer Function) tasarimi
[b, a] = ellip(N, Rp, Rs, Wn, 'low');

%% 2. MADDE: Katsayilari 16, 12 ve 8 bite yuvarlama (Direct Form)
b_16 = quantize_coeffs(b, 16, false); a_16 = quantize_coeffs(a, 16, true);
b_12 = quantize_coeffs(b, 12, false); a_12 = quantize_coeffs(a, 12, true);
b_8  = quantize_coeffs(b, 8,  false); a_8  = quantize_coeffs(a, 8,  true);

%% 3. MADDE: Genlik Yaniti (Hz) ve Kutup-Sifir Diyagrami (Direct Form)
N_fft = 4096;
[H_orig, f] = freqz(b, a, N_fft, fs);
[H_16, ~]   = freqz(b_16, a_16, N_fft, fs);
[H_12, ~]   = freqz(b_12, a_12, N_fft, fs);
[H_8, ~]    = freqz(b_8, a_8, N_fft, fs);

% Grafik 1: Doğrudan Form Genlik Yanıtları
figure('Name', 'Dogrudan Form Genlik Yanitlari', 'Position', [100 100 900 500]);
plot(f, 20*log10(abs(H_orig)), 'k', 'LineWidth', 2); hold on;
plot(f, 20*log10(abs(H_16)), 'b--', 'LineWidth', 1.5);
plot(f, 20*log10(abs(H_12)), 'r-.', 'LineWidth', 1.5);
plot(f, 20*log10(abs(H_8)), 'g:', 'LineWidth', 1.5);
grid on;
xlabel('Frekans (Hz)');
ylabel('Genlik (dB)');
title('Doğrudan Form (Direct Form) Eliptik Filtre Genlik Yanıtı (N = 8)');
legend('Orijinal (64-bit Float)', '16-bit', '12-bit', '8-bit', 'Location', 'northeast');
ylim([-100 20]);

% Grafik 2: Doğrudan Form Kutup-Sıfır Diyagramları (Kutupların Kayması)
figure('Name', 'Dogrudan Form Kutup-Sifir Diyagrami', 'Position', [150 100 1000 700]);
subplot(2,2,1); zplane(b, a); title('Orijinal (Float) Kutup-Sıfır');
xlabel('Gerçek Kısım'); ylabel('Sanal Kısım');

subplot(2,2,2); zplane(b_16, a_16); title('16-bit Nicelendirilmiş (Direct Form)');
xlabel('Gerçek Kısım'); ylabel('Sanal Kısım');

subplot(2,2,3); zplane(b_12, a_12); title('12-bit Nicelendirilmiş (Direct Form)');
xlabel('Gerçek Kısım'); ylabel('Sanal Kısım');

subplot(2,2,4); zplane(b_8, a_8); title('8-bit Nicelendirilmiş (Direct Form)');
xlabel('Gerçek Kısım'); ylabel('Sanal Kısım');

% Kararlilik kontrolu ve Elle Hesap Verileri (Command Window Ciktisi)
fprintf('--- DOGRUDAN FORM MAKSIMUM KUTUP YARICAPLARI ---\n');
fprintf('Orijinal Maks Kutup Yaricapi : %.5f\n', max(abs(roots(a))));
fprintf('16-bit Maks Kutup Yaricapi   : %.5f\n', max(abs(roots(a_16))));
fprintf('12-bit Maks Kutup Yaricapi   : %.5f\n', max(abs(roots(a_12))));
fprintf('8-bit Maks Kutup Yaricapi    : %.5f\n\n', max(abs(roots(a_8))));

%% 4. MADDE: İkinci Dereceden Bölümler (SOS - tf2sos) ile Tekrarlama ve Karşılaştırma
[sos, g] = tf2sos(b, a);

% SOS matrisindeki katsayilari 16, 12 ve 8 bite yuvarlama
sos_16 = quantize_sos(sos, 16);
sos_12 = quantize_sos(sos, 12);
sos_8  = quantize_sos(sos, 8);

% SOS yapilarinin frekans yanitlarini hesaplama
[Hsos_orig, f] = freqz(sos, N_fft, fs); Hsos_orig = g * Hsos_orig;
[Hsos_16, ~]   = freqz(sos_16, N_fft, fs); Hsos_16 = g * Hsos_16;
[Hsos_12, ~]   = freqz(sos_12, N_fft, fs); Hsos_12 = g * Hsos_12;
[Hsos_8, ~]    = freqz(sos_8, N_fft, fs);  Hsos_8  = g * Hsos_8;

fprintf('--- SOS YAPISI MAKSIMUM KUTUP YARICAPLARI ---\n');
[~, p_sos_orig, ~] = sos2zp(sos);
[~, p_sos16, ~]    = sos2zp(sos_16);
[~, p_sos12, ~]    = sos2zp(sos_12);
[~, p_sos8, ~]     = sos2zp(sos_8);
fprintf('Orijinal SOS Maks Kutup Yaricapi : %.5f\n', max(abs(p_sos_orig)));
fprintf('16-bit SOS Maks Kutup Yaricapi   : %.5f\n', max(abs(p_sos16)));
fprintf('12-bit SOS Maks Kutup Yaricapi   : %.5f\n', max(abs(p_sos12)));
fprintf('8-bit SOS Maks Kutup Yaricapi    : %.5f\n\n', max(abs(p_sos8)));

% Grafik 3: SOS Yapısı Genlik Yanıtları
figure('Name', 'SOS Yapisi Genlik Yanitlari', 'Position', [200 100 900 500]);
plot(f, 20*log10(abs(Hsos_orig)), 'k', 'LineWidth', 2); hold on;
plot(f, 20*log10(abs(Hsos_16)), 'b--', 'LineWidth', 1.5);
plot(f, 20*log10(abs(Hsos_12)), 'r-.', 'LineWidth', 1.5);
plot(f, 20*log10(abs(Hsos_8)), 'g:', 'LineWidth', 1.5);
grid on;
xlabel('Frekans (Hz)');
ylabel('Genlik (dB)');
title('İkinci Dereceden Bölümler (SOS) Eliptik Filtre Genlik Yanıtı (N = 8)');
legend('Orijinal SOS', '16-bit SOS', '12-bit SOS', '8-bit SOS', 'Location', 'northeast');
ylim([-100 20]);

% Grafik 4: Doğrudan Form vs SOS Kutup Konumları Karşılaştırması (12-bit)
figure('Name', 'Dogrudan Form vs SOS Kutup Karsilastirmasi', 'Position', [250 150 900 450]);
subplot(1,2,1);
[z_df12, p_df12, ~] = tf2zpk(b_12, a_12);
zplane(z_df12, p_df12);
title('12-bit Doğrudan Form (Kutuplar Dağılmış/Kararsız)');
xlabel('Gerçek Kısım'); ylabel('Sanal Kısım');

subplot(1,2,2);
zplane(z_sos12_plot(sos_12), p_sos12);
title('12-bit SOS Yapısı (Kutuplar Korunmuş/Kararlı)');
xlabel('Gerçek Kısım'); ylabel('Sanal Kısım');

%% --- YARDIMCI FONKSIYONLAR ---
function q_c = quantize_coeffs(c, B, is_denom)
    % Bir katsayi vektorunu B-bitlik sabit noktali (fixed-point) formata yuvarlar
    if nargin < 3
        is_denom = false;
    end
    max_val = max(abs(c));
    % Tam sayi kismi icin gereken bit sayisi (Tasmayi onlemek icin)
    I = ceil(log2(max_val + eps)); 
    % Kesir kismi icin kalan bit sayisi (1 bit isaret biti cikarilir)
    Q = B - 1 - I;
    delta = 2^(-Q); % Kuantalama adim araligi (cozunurluk)
    q_c = round(c / delta) * delta;
    if is_denom
        q_c(1) = 1.0; % Payda polinomunda a(1) = 1.0 sabit kalmalidir
    end
end

function q_sos = quantize_sos(sos, B)
    % SOS matrisinin her bir satirini (2. dereceden bolumu) ayri ayri nicelendirir
    q_sos = zeros(size(sos));
    for i = 1:size(sos, 1)
        q_sos(i, 1:3) = quantize_coeffs(sos(i, 1:3), B, false); % Pay (b) katsayilari
        q_sos(i, 4:6) = quantize_coeffs(sos(i, 4:6), B, true);  % Payda (a) katsayilari
    end
end

function z = z_sos12_plot(sos_mat)
    [z, ~, ~] = sos2zp(sos_mat);
end