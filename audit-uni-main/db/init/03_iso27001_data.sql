-- ===========================
-- ISO 27001 AUDIT DATA
-- ===========================
-- Set client encoding to UTF-8
SET client_encoding = 'UTF8';

-- Tworzenie przykładowego audytu ISO 27001
INSERT INTO audit (id, title, location, started_at, finished_at, notes, owner_id) VALUES 
('550e8400-e29b-41d4-a716-446655440001', 'Audit ISO 27001 - Template', 'Centrala', '2025-01-01 09:00:00+00', '2025-01-31 17:00:00+00', 'Szablon audytu ISO 27001', (SELECT id FROM app_user LIMIT 1))
ON CONFLICT DO NOTHING;

-- Sekcje audytu ISO 27001
INSERT INTO audit_section (id, audit_id, section_number, title, description) VALUES 
('550e8400-e29b-41d4-a716-446655440011', '550e8400-e29b-41d4-a716-446655440001', 1, 'Kontekst organizacji', 'Zrozumienie organizacji i jej kontekstu'),
('550e8400-e29b-41d4-a716-446655440012', '550e8400-e29b-41d4-a716-446655440001', 2, 'Przywództwo', 'Przywództwo i zaangażowanie kierownictwa'),
('550e8400-e29b-41d4-a716-446655440013', '550e8400-e29b-41d4-a716-446655440001', 3, 'Planowanie', 'Planowanie systemu zarządzania bezpieczeństwem informacji'),
('550e8400-e29b-41d4-a716-446655440014', '550e8400-e29b-41d4-a716-446655440001', 4, 'Wsparcie', 'Wsparcie i zasoby'),
('550e8400-e29b-41d4-a716-446655440015', '550e8400-e29b-41d4-a716-446655440001', 5, 'Działanie', 'Działanie operacyjne'),
('550e8400-e29b-41d4-a716-446655440016', '550e8400-e29b-41d4-a716-446655440001', 6, 'Ocena działania', 'Ocena działania systemu'),
('550e8400-e29b-41d4-a716-446655440017', '550e8400-e29b-41d4-a716-446655440001', 7, 'Doskonalenie', 'Ciągłe doskonalenie'),
('550e8400-e29b-41d4-a716-446655440018', '550e8400-e29b-41d4-a716-446655440001', 8, 'Bezpieczeństwo zasobów ludzkich', 'Zarządzanie bezpieczeństwem personelu'),
('550e8400-e29b-41d4-a716-446655440019', '550e8400-e29b-41d4-a716-446655440001', 9, 'Bezpieczeństwo fizyczne i środowiskowe', 'Ochrona fizyczna i środowiskowa'),
('550e8400-e29b-41d4-a716-446655440020', '550e8400-e29b-41d4-a716-446655440001', 10, 'Zarządzanie komunikacją i działaniem', 'Zarządzanie operacyjne'),
('550e8400-e29b-41d4-a716-446655440021', '550e8400-e29b-41d4-a716-446655440001', 11, 'Środowisko technologiczne', 'Bezpieczeństwo systemów i sieci')
ON CONFLICT DO NOTHING;

-- Pytania dla sekcji 1: Kontekst organizacji
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440011', 1, 'Czy organizacja zidentyfikowała zewnętrzne i wewnętrzne zagadnienia istotne dla jej celu?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440011', 2, 'Czy organizacja określiła zainteresowane strony istotne dla SZBI?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440011', 3, 'Czy określono wymagania tych zainteresowanych stron?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440011', 4, 'Czy określono zakres systemu zarządzania bezpieczeństwem informacji?', 'yes_no');

-- Pytania dla sekcji 2: Przywództwo
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440012', 1, 'Czy najwyższe kierownictwo wykazuje przywództwo i zaangażowanie w SZBI?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440012', 2, 'Czy ustanowiono politykę bezpieczeństwa informacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440012', 3, 'Czy polityka jest odpowiednia do celu organizacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440012', 4, 'Czy polityka zawiera zobowiązanie do ciągłego doskonalenia?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440012', 5, 'Czy polityka jest komunikowana w organizacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440012', 6, 'Czy wyznaczono role, odpowiedzialności i uprawnienia?', 'yes_no');

-- Pytania dla sekcji 3: Planowanie
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 1, 'Czy organizacja określiła ryzyka i szanse które należy uwzględnić?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 2, 'Czy przeprowadzono ocenę ryzyka bezpieczeństwa informacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 3, 'Czy opracowano plan postępowania z ryzykiem?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 4, 'Czy określono cele bezpieczeństwa informacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 5, 'Czy cele są mierzalne?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 6, 'Czy cele są monitorowane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 7, 'Czy cele są komunikowane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440013', 8, 'Czy cele są aktualizowane w razie potrzeby?', 'yes_no');

-- Pytania dla sekcji 4: Wsparcie
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 1, 'Czy organizacja określiła i zapewniła zasoby potrzebne do SZBI?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 2, 'Czy personel jest kompetentny w zakresie bezpieczeństwa informacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 3, 'Czy personel zdaje sobie sprawę z polityki bezpieczeństwa?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 4, 'Czy organizacja określiła potrzeby komunikacji dotyczące SZBI?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 5, 'Czy ustanowiono procesy komunikacji wewnętrznej i zewnętrznej?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 6, 'Czy informacje udokumentowane są kontrolowane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 7, 'Czy informacje udokumentowane są dostępne tam gdzie są potrzebne?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440014', 8, 'Czy informacje udokumentowane są odpowiednio chronione?', 'yes_no');

-- Pytania dla sekcji 5: Działanie
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440015', 1, 'Czy organizacja planuje, wdraża i kontroluje procesy potrzebne do SZBI?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440015', 2, 'Czy przeprowadzono ocenę ryzyka bezpieczeństwa informacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440015', 3, 'Czy wdrożono plan postępowania z ryzykiem?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440015', 4, 'Czy zachowano udokumentowane informacje jako dowód planowanych działań?', 'yes_no');

-- Pytania dla sekcji 6: Ocena działania
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440016', 1, 'Czy organizacja ocenia działanie i skuteczność SZBI?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440016', 2, 'Czy określono co ma być monitorowane i mierzone?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440016', 3, 'Czy określono metody monitorowania, pomiaru, analizy i oceny?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440016', 4, 'Czy określono kiedy monitorowanie i pomiary mają być wykonywane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440016', 5, 'Czy określono kto ma analizować i oceniać wyniki?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440016', 6, 'Czy organizacja przeprowadza audyty wewnętrzne w zaplanowanych odstępach?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440016', 7, 'Czy najwyższe kierownictwo dokonuje przeglądu SZBI w zaplanowanych odstępach?', 'yes_no');

-- Pytania dla sekcji 7: Doskonalenie
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440017', 1, 'Czy organizacja ciągle doskonali przydatność, adekwatność i skuteczność SZBI?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440017', 2, 'Czy w przypadku niezgodności podjęto działania korygujące?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440017', 3, 'Czy działania korygujące są odpowiednie do skutków niezgodności?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440017', 4, 'Czy organizacja ciągle doskonali SZBI?', 'yes_no');

-- Pytania dla sekcji 8: Bezpieczeństwo zasobów ludzkich
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 1, 'Czy sprawdzono przeszłość wszystkich kandydatów do zatrudnienia?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 2, 'Czy warunki zatrudnienia zawierają odpowiedzialności za bezpieczeństwo informacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 3, 'Czy kierownictwo wymaga od pracowników stosowania bezpieczeństwa zgodnie z politykami?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 4, 'Czy wszyscy pracownicy otrzymali odpowiednie szkolenie z zakresu bezpieczeństwa?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 5, 'Czy istnieje formalny proces dyscyplinarny dla pracowników łamiących polityki?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 6, 'Czy odpowiedzialności za bezpieczeństwo informacji obowiązują po zakończeniu zatrudnienia?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 7, 'Czy zwracane są wszystkie aktywa organizacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440018', 8, 'Czy usuwane są prawa dostępu?', 'yes_no');

-- Pytania dla sekcji 9: Bezpieczeństwo fizyczne i środowiskowe
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 1, 'Czy zdefiniowane są bezpieczne obszary?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 2, 'Czy bezpieczne obszary są chronione odpowiednią kontrolą wejścia?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 3, 'Czy ustanowiono ochronę przed zagrożeniami środowiskowymi?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 4, 'Czy praca w bezpiecznych obszarach jest chroniona?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 5, 'Czy punkty dostawy i ładowania są kontrolowane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 6, 'Czy sprzęt jest chroniony?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 7, 'Czy sprzęt jest konserwowany w sposób zapewniający dostępność i integralność?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 8, 'Czy aktywa są usuwane z terenu firmy z autoryzacją?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 9, 'Czy sprzęt jest bezpiecznie usuwany lub ponownie używany?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 10, 'Czy niezabezpieczone sprzęty są chronione?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 11, 'Czy stosowana jest polityka czystego biurka i czystego ekranu?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440019', 12, 'Czy nośniki są bezpiecznie usuwane?', 'yes_no');

-- Pytania dla sekcji 10: Zarządzanie komunikacją i działaniem
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440020', 1, 'Czy udokumentowane są procedury operacyjne?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440020', 2, 'Czy zarządzanie zmianami jest kontrolowane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440020', 3, 'Czy monitorowane jest wykorzystanie zasobów?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440020', 4, 'Czy systemy są oddzielone od systemów rozwoju i testowania?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440020', 5, 'Czy oprogramowanie dostawców jest chronione?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440020', 6, 'Czy zarządzanie podatnościami techniczymi jest wdrożone?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440020', 7, 'Czy audyty systemów informatycznych są przeprowadzane?', 'yes_no');

-- Pytania dla sekcji 11: Środowisko technologiczne
INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer_type) VALUES 
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 1, 'Czy kontrola dostępu do sieci jest wdrożona?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 2, 'Czy usługi sieciowe są zarządzane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 3, 'Czy segregacja w sieciach jest wdrożona?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 4, 'Czy zarządzanie dostępem użytkowników jest ustanowione?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 5, 'Czy rejestracja i wyrejestrowanie użytkowników jest kontrolowane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 6, 'Czy zarządzanie dostępem uprzywilejowanym jest wdrożone?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 7, 'Czy zarządzanie informacjami uwierzytelniającymi użytkowników jest bezpieczne?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 8, 'Czy systemy uwierzytelniania są zarządzane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 9, 'Czy kontrola dostępu do programów i informacji jest ustanowiona?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 10, 'Czy kryptografia jest używana do ochrony informacji?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 11, 'Czy bezpieczeństwo plików systemowych jest zapewnione?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 12, 'Czy kontrola oprogramowania na systemach operacyjnych jest wdrożona?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 13, 'Czy ograniczenie instalacji oprogramowania jest wdrożone?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 14, 'Czy audytowanie systemu jest wdrożone?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 15, 'Czy ochrona informacji dziennika audytu jest zapewniona?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 16, 'Czy działania administratora i operatora są rejestrowane?', 'yes_no'),
('550e8400-e29b-41d4-a716-446655440001', '550e8400-e29b-41d4-a716-446655440021', 17, 'Czy synchronizacja zegarów jest wdrożona?', 'yes_no');