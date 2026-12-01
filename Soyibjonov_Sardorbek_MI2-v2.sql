-- ============================================================================
-- QO'QON UNIVERSITETI | Raqamli texnologiyalar va matematika kafedrasi
-- Fan: Geoaxborot texnologiyalar (GEOT16MBK) | 2-mustaqil ish
-- Talaba: SOYIBJONOV SARDORBEK SARVAR O'G'LI (Variant №17)
-- Mavzu: Madaniyat markazi yoki teatr hududi (Binolar - Zallar - Tadbirlar)
-- Sana holati: 2026-yil 1-dekabr (2026-12) holatiga moslashtirilgan
-- Muhit: SQLite (sqliteonline.com)
-- ============================================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS Tadbirlar;
DROP TABLE IF EXISTS Zallar;
DROP TABLE IF EXISTS Binolar;

-- 1. Binolar jadvali
CREATE TABLE Binolar (
    bino_id INTEGER PRIMARY KEY AUTOINCREMENT,
    bino_nomi TEXT NOT NULL,
    bino_turi TEXT NOT NULL CHECK (bino_turi IN ('madaniy', 'mamuriy', 'xojalik', 'ochiq_maydon')),
    qavat_soni INTEGER NOT NULL CHECK (qavat_soni >= 0),
    maydon_m2 REAL NOT NULL CHECK (maydon_m2 > 0)
);

-- 2. Zallar jadvali (Binolar jadvaliga tashqi kalit orqali bog'langan)
CREATE TABLE Zallar (
    zal_id INTEGER PRIMARY KEY AUTOINCREMENT,
    bino_id INTEGER NOT NULL,
    zal_nomi TEXT NOT NULL,
    sigim INTEGER NOT NULL CHECK (sigim > 0),
    sahna_mavjud INTEGER NOT NULL CHECK (sahna_mavjud IN (0, 1)),
    FOREIGN KEY (bino_id) REFERENCES Binolar(bino_id) ON DELETE CASCADE
);

-- 3. Tadbirlar jadvali (Zallar jadvaliga tashqi kalit orqali bog'langan)
CREATE TABLE Tadbirlar (
    tadbir_id INTEGER PRIMARY KEY AUTOINCREMENT,
    zal_id INTEGER NOT NULL,
    tadbir_nomi TEXT NOT NULL,
    janr TEXT NOT NULL,
    otkazilish_sana TEXT NOT NULL,
    tomoshabin_soni INTEGER NOT NULL CHECK (tomoshabin_soni >= 0),
    FOREIGN KEY (zal_id) REFERENCES Zallar(zal_id) ON DELETE CASCADE
);

-- Ma'lumotlarni kiritish (2026-yil noyabr-dekabr repertuar va tadbirlar jadvali)
INSERT INTO Binolar (bino_nomi, bino_turi, qavat_soni, maydon_m2) VALUES
('Asosiy teatr binosi', 'madaniy', 3, 2450.5),
('Katta konsert zali bloki', 'madaniy', 2, 1820.0),
('Kassa va ko''rgazma pavilyoni', 'madaniy', 1, 540.0),
('Yozgi sahna va dam olish maydoni', 'ochiq_maydon', 0, 1550.0);

INSERT INTO Zallar (bino_id, zal_nomi, sigim, sahna_mavjud) VALUES
(1, 'Katta drama zali', 450, 1),
(1, 'Kichik eksperimental zal', 120, 1),
(2, 'Filarmoniya zali', 320, 1),
(2, 'Kamera musiqa zali', 180, 1),
(3, 'Ko''rgazma va taqdimot zali', 140, 0),
(4, 'Ochiq osmon ostidagi sahna', 600, 1);

INSERT INTO Tadbirlar (zal_id, tadbir_nomi, janr, otkazilish_sana, tomoshabin_soni) VALUES
(1, 'Nodirabegim dramasi', 'Drama', '2026-11-08', 415),
(1, 'Furqat hayoti va ijodi', 'Tarixiy spektakl', '2026-11-22', 432),
(1, 'Qishki mavsum ochilishi', 'Drama', '2026-12-01', 405),
(1, 'Yangi yil ertagi', 'Bolalar spektakli', '2026-12-19', 390),
(2, 'Kamera pyesasi', 'Psixologik drama', '2026-11-14', 108),
(2, 'Ijodiy uchrashuv va kecha', 'Adabiy-badiiy', '2026-12-05', 114),
(3, 'Simfonik orkestr konserti', 'Klassik musiqa', '2026-11-19', 298),
(3, 'Dekabr musiqiy oqshomi', 'An''anaviy musiqa', '2026-12-12', 286),
(4, 'Dutor va tanbur oqshomi', 'Milliy musiqa', '2026-12-08', 162),
(5, 'Qo''qon hunarmandlari ko''rgazmasi', 'Ko''rgazma', '2026-12-01', 128),
(6, 'Kuzgi san''at yakuni', 'Festival', '2026-11-11', 530),
(6, 'Qishki ochiq maydon dasturi', 'Konsert', '2026-12-24', 495);

-- ============================================================================
-- TAHLILIY VA MAJBURIY SQL SO'ROVLAR (5 TA)
-- ============================================================================

-- 1-SO'ROV (MAJBURIY #1 | JOIN + GROUP BY): Har bir zaldagi oylik tadbirlar soni
SELECT
    z.zal_id,
    z.zal_nomi,
    b.bino_nomi,
    strftime('%Y-%m', t.otkazilish_sana) AS oy,
    COUNT(t.tadbir_id) AS oylik_tadbirlar_soni
FROM Tadbirlar t
JOIN Zallar z ON t.zal_id = z.zal_id
JOIN Binolar b ON z.bino_id = b.bino_id
GROUP BY z.zal_id, z.zal_nomi, b.bino_nomi, strftime('%Y-%m', t.otkazilish_sana)
ORDER BY oy ASC, oylik_tadbirlar_soni DESC;

-- 2-SO'ROV (MAJBURIY #2 | JOIN): Sig'imi 200 o'rindan katta zallardagi tadbirlar
SELECT
    t.tadbir_id,
    t.tadbir_nomi,
    t.janr,
    t.otkazilish_sana,
    z.zal_nomi,
    z.sigim,
    t.tomoshabin_soni
FROM Tadbirlar t
JOIN Zallar z ON t.zal_id = z.zal_id
WHERE z.sigim > 200
ORDER BY z.sigim DESC, t.otkazilish_sana ASC;

-- 3-SO'ROV (JOIN + GROUP BY): Har bir bino bo'yicha o'tkazilgan tadbirlar va jami tomoshabinlar soni
SELECT
    b.bino_id,
    b.bino_nomi,
    COUNT(DISTINCT z.zal_id) AS zallar_soni,
    COUNT(t.tadbir_id) AS jami_tadbirlar,
    COALESCE(SUM(t.tomoshabin_soni), 0) AS jami_tomoshabinlar
FROM Binolar b
LEFT JOIN Zallar z ON b.bino_id = z.bino_id
LEFT JOIN Tadbirlar t ON z.zal_id = t.zal_id
GROUP BY b.bino_id, b.bino_nomi
ORDER BY jami_tomoshabinlar DESC;

-- 4-SO'ROV (JOIN): Har bir tadbir bo'yicha zal sig'imidan foydalanish ko'rsatkichi (%)
SELECT
    t.tadbir_nomi,
    z.zal_nomi,
    z.sigim,
    t.tomoshabin_soni,
    ROUND((CAST(t.tomoshabin_soni AS REAL) / z.sigim) * 100, 1) AS tolganlik_foizi
FROM Tadbirlar t
JOIN Zallar z ON t.zal_id = z.zal_id
ORDER BY tolganlik_foizi DESC;

-- 5-SO'ROV (GROUP BY): Janrlar bo'yicha tadbirlar soni va o'rtacha tomoshabinlar soni
SELECT
    janr,
    COUNT(tadbir_id) AS tadbirlar_soni,
    ROUND(AVG(tomoshabin_soni), 1) AS ortacha_tomoshabin,
    MAX(tomoshabin_soni) AS maksimal_tomoshabin
FROM Tadbirlar
GROUP BY janr
ORDER BY tadbirlar_soni DESC, ortacha_tomoshabin DESC;
