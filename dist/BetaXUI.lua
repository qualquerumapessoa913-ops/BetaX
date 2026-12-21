-- ============================================================
-- BetaXUI.lua
-- ============================================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Theme = {
    Bg       = Color3.fromRGB(14, 14, 18),
    Surface  = Color3.fromRGB(22, 22, 28),
    Surface2 = Color3.fromRGB(32, 32, 40),
    Border   = Color3.fromRGB(45, 45, 55),
    Primary  = Color3.fromRGB(0, 180, 255),
    Success  = Color3.fromRGB(0, 220, 130),
    Danger   = Color3.fromRGB(255, 70, 70),
    Warning  = Color3.fromRGB(255, 180, 60),
    Info     = Color3.fromRGB(88, 101, 242),
    Text     = Color3.fromRGB(240, 240, 250),
    TextDim  = Color3.fromRGB(150, 155, 170),
    Font     = Enum.Font.GothamMedium,
    FontBold = Enum.Font.GothamBold,
}

local KEYS = {
    "window_title","loading","tab_combat","tab_weapon","tab_movement","tab_visuals",
    "tab_settings","tab_language","tab_credits","sec_aim","sec_hitbox","sec_triggerbot",
    "sec_melee","sec_recoil","sec_firerate","sec_auto","sec_speed","sec_jump",
    "sec_anti_afk","sec_esp","sec_esp_modules","sec_environment","sec_create_config",
    "sec_saved_configs","sec_optimizations","sec_danger","sec_founder","sec_community",
    "sec_version","sec_languages","feat_silent_headshot","feat_silent_fov","feat_aimbot",
    "feat_aimbot_mode","feat_aimbot_fov","feat_wall_check","feat_head_expander",
    "feat_head_size","feat_backstab","feat_triggerbot","feat_trigger_delay",
    "feat_no_recoil","feat_rapid_fire","feat_fast_reload","feat_insta_reload",
    "feat_auto_shoot","feat_auto_shoot_fov","feat_speed","feat_speed_value",
    "feat_infinite_jump","feat_anti_afk","feat_player_esp","feat_esp_box",
    "feat_esp_name","feat_esp_distance","feat_esp_health","feat_esp_tracer",
    "feat_esp_headdot","feat_max_distance","feat_low_graphics","feat_no_shadows",
    "feat_no_fog","feat_no_particles","placeholder_config","no_configs","btn_load",
    "btn_refresh","btn_disable_autoload","btn_max_fps","btn_reset_opt","btn_unload",
    "notify_saved","notify_loaded","notify_error","notify_failed_save","notify_not_found",
    "notify_corrupted","notify_deleted","notify_autoload_set","notify_autoload_off",
    "notify_boost_on","notify_opt_reset","notify_unloaded","notify_refreshed",
    "notify_copied","credits_founder","credits_discord","btn_copy_discord",
    "credits_copyright","lang_desc","notify_lang_changed","notify_arsenal_loaded",
    "mode_legit","mode_normal","key_label","notify_unsupported",
    "notify_keybind_blocked","notify_keybind_in_use","notify_k_reserved","msg_key_in_use"
}

local INDEX = {}
for i, k in ipairs(KEYS) do INDEX[k] = i end

local LOCALES = {
    en = "BETAX|Loading...|Combat|Weapon|Movement|Visuals|Settings|Language|Credits|AIM|HITBOX|TRIGGERBOT|MELEE|RECOIL|FIRE RATE|AUTO|SPEED|JUMP|ANTI-AFK|ESP|ESP MODULES|ENVIRONMENT|CREATE CONFIG|SAVED CONFIGS|OPTIMIZATIONS|DANGER ZONE|FOUNDER & DEVELOPER|COMMUNITY|VERSION|LANGUAGES|Silent Headshot|Silent FOV|Aimbot|Aimbot Mode|Aimbot FOV|Wall Check|Head Expander|Head Size|Backstab|Triggerbot|Trigger Delay|No Recoil|Rapid Fire|Fast Reload|Insta Reload|Auto Shoot|Auto Shoot FOV|Speed|Speed Value|Infinite Jump|Anti-AFK|Player ESP|ESP Box|ESP Name|ESP Distance|ESP Health|ESP Tracer|ESP Head Dot|Max Distance|Low Graphics|No Shadows|No Fog|No Particles|Config name + Enter to save...|No configs saved yet.|Load|Refresh List|Disable Autoload|Max FPS Boost|Reset Optimizations|Unload Script|Saved: %s|Loaded: %s|Error|Failed to save|Config not found|Corrupted|Deleted: %s|Autoload set: %s|Autoload disabled|All optimizations ON|Optimizations reset|Script unloaded|Config list updated|Discord link copied!|Sr Red|discord.gg/j3TkJh6uYp|Copy Discord Link|© 2026 Sr Red|Click a language to translate the entire interface.|Language set to %s|Arsenal loaded successfully|Legit|Normal|Key|Unsupported game|Keybind Blocked|Keybind In Use|K is reserved for Minimize|%s is already bound to: %s",
    pt = "BETAX|Carregando...|Combat|Arma|Movimento|Visual|Config|Idioma|Créditos|MIRA|HITBOX|TRIGGERBOT|CORPO A CORPO|RECUO|CADÊNCIA|AUTO|VELOCIDADE|PULO|ANTI-AFK|ESP|MÓDULOS ESP|AMBIENTE|CRIAR CONFIG|CONFIGS SALVOS|OTIMIZAÇÕES|ZONA DE PERIGO|FUNDADOR & DEV|COMUNIDADE|VERSÃO|IDIOMAS|Silent Headshot|FOV Silent|Aimbot|Modo Aimbot|FOV Aimbot|Wall Check|Head Expander|Tamanho Cabeça|Backstab|Triggerbot|Delay Trigger|Sem Recuo|Rapid Fire|Reload Rápido|Insta Reload|Auto Shoot|FOV Auto Shoot|Velocidade|Valor Velocidade|Pulo Infinito|Anti-AFK|ESP Jogador|ESP Caixa|ESP Nome|ESP Distância|ESP Vida|ESP Tracer|ESP Ponto Cabeça|Distância Máx|Gráficos Baixos|Sem Sombras|Sem Névoa|Sem Partículas|Nome do config + Enter para salvar...|Nenhum config salvo ainda.|Carregar|Atualizar Lista|Desativar Autoload|Boost FPS Máx|Resetar Otimizações|Descarregar Script|Salvo: %s|Carregado: %s|Erro|Falha ao salvar|Config não encontrado|Corrompido|Deletado: %s|Autoload definido: %s|Autoload desativado|Todas otimizações ON|Otimizações resetadas|Script descarregado|Lista de configs atualizada|Link do Discord copiado!|Sr Red|discord.gg/j3TkJh6uYp|Copiar Link Discord|© 2026 Sr Red|Clique em um idioma para traduzir toda a interface.|Idioma definido para %s|Arsenal carregado com sucesso|Legit|Normal|Tecla|Jogo não suportado|Keybind Bloqueada|Keybind Em Uso|K reservada para Minimizar|%s já está em: %s",
    es = "BETAX|Cargando...|Combate|Arma|Movimiento|Visuales|Ajustes|Idioma|Créditos|APUNTADO|HITBOX|TRIGGERBOT|CUERPO A CUERPO|RETROCESO|CADENCIA|AUTO|VELOCIDAD|SALTO|ANTI-AFK|ESP|MÓDULOS ESP|ENTORNO|CREAR CONFIG|CONFIGS GUARDADOS|OPTIMIZACIONES|ZONA DE PELIGRO|FUNDADOR & DEV|COMUNIDAD|VERSIÓN|IDIOMAS|Silent Headshot|FOV Silent|Aimbot|Modo Aimbot|FOV Aimbot|Wall Check|Head Expander|Tamaño Cabeza|Backstab|Triggerbot|Retardo Trigger|Sin Retroceso|Rapid Fire|Recarga Rápida|Insta Recarga|Auto Shoot|FOV Auto Shoot|Velocidad|Valor Velocidad|Salto Infinito|Anti-AFK|ESP Jugador|ESP Caja|ESP Nombre|ESP Distancia|ESP Vida|ESP Tracer|ESP Punto Cabeza|Distancia Máx|Gráficos Bajos|Sin Sombras|Sin Niebla|Sin Partículas|Nombre config + Enter para guardar...|Aún no hay configs guardados.|Cargar|Actualizar Lista|Desactivar Autoload|Boost FPS Máx|Restablecer Optimizaciones|Descargar Script|Guardado: %s|Cargado: %s|Error|Error al guardar|Config no encontrado|Corrupto|Eliminado: %s|Autoload establecido: %s|Autoload desactivado|Todas optimizaciones ON|Optimizaciones restablecidas|Script descargado|Lista de configs actualizada|¡Enlace de Discord copiado!|Sr Red|discord.gg/j3TkJh6uYp|Copiar Enlace Discord|© 2026 Sr Red|Haz clic en un idioma para traducir toda la interfaz.|Idioma establecido a %s|Arsenal cargado correctamente|Legit|Normal|Tecla|Juego no soportado|Keybind Bloqueada|Keybind En Uso|K reservada para Minimizar|%s ya está en: %s",
    fr = "BETAX|Chargement...|Combat|Arme|Mouvement|Visuels|Paramètres|Langue|Crédits|VISÉE|HITBOX|TRIGGERBOT|MÊLÉE|RECUL|CADENCE|AUTO|VITESSE|SAUT|ANTI-AFK|ESP|MODULES ESP|ENVIRONNEMENT|CRÉER CONFIG|CONFIGS SAUVEGARDÉES|OPTIMISATIONS|ZONE DANGER|FONDATEUR & DEV|COMMUNAUTÉ|VERSION|LANGUES|Silent Headshot|FOV Silent|Aimbot|Mode Aimbot|FOV Aimbot|Wall Check|Head Expander|Taille Tête|Backstab|Triggerbot|Délai Trigger|Sans Recul|Rapid Fire|Rechargement Rapide|Insta Rechargement|Auto Shoot|FOV Auto Shoot|Vitesse|Valeur Vitesse|Saut Infini|Anti-AFK|ESP Joueur|ESP Boîte|ESP Nom|ESP Distance|ESP Vie|ESP Tracer|ESP Point Tête|Distance Max|Graphismes Bas|Sans Ombres|Sans Brouillard|Sans Particules|Nom config + Entrée pour sauvegarder...|Aucun config sauvegardé.|Charger|Actualiser Liste|Désactiver Autoload|Boost FPS Max|Réinitialiser Optimisations|Décharger Script|Sauvegardé: %s|Chargé: %s|Erreur|Échec de sauvegarde|Config introuvable|Corrompu|Supprimé: %s|Autoload défini: %s|Autoload désactivé|Toutes optimisations ON|Optimisations réinitialisées|Script déchargé|Liste des configs mise à jour|Lien Discord copié!|Sr Red|discord.gg/j3TkJh6uYp|Copier Lien Discord|© 2026 Sr Red|Cliquez sur une langue pour traduire toute l'interface.|Langue définie sur %s|Arsenal chargé avec succès|Legit|Normal|Touche|Jeu non supporté|Keybind Bloquée|Keybind Utilisée|K réservée pour Minimiser|%s est déjà sur: %s",
    de = "BETAX|Laden...|Kampf|Waffe|Bewegung|Visuell|Einstellungen|Sprache|Credits|ZIELEN|HITBOX|TRIGGERBOT|NAHKAMPF|RÜCKSTOSS|FEUERRATE|AUTO|GESCHWINDIGKEIT|SPRUNG|ANTI-FK|ESP|ESP MODULE|UMGEBUNG|CONFIG ERSTELLEN|GESPEICHERTE CONFIGS|OPTIMIERUNGEN|GEFAHRENZONE|GRÜNDER & DEV|COMMUNITY|VERSION|SPRACHEN|Silent Headshot|Silent FOV|Aimbot|Aimbot Modus|Aimbot FOV|Wall Check|Head Expander|Kopfgröße|Backstab|Triggerbot|Trigger Verzögerung|Kein Rückstoß|Rapid Fire|Schnelles Nachladen|Insta Nachladen|Auto Shoot|Auto Shoot FOV|Geschwindigkeit|Geschwindigkeitswert|Unendlich Springen|Anti-AFK|Spieler ESP|ESP Box|ESP Name|ESP Distanz|ESP Leben|ESP Tracer|ESP Kopfpunkt|Max Distanz|Niedrige Grafik|Keine Schatten|Kein Nebel|Keine Partikel|Config Name + Enter zum Speichern...|Noch keine Configs gespeichert.|Laden|Liste Aktualisieren|Autoload Deaktivieren|Max FPS Boost|Optimierungen Zurücksetzen|Script Entladen|Gespeichert: %s|Geladen: %s|Fehler|Speichern fehlgeschlagen|Config nicht gefunden|Beschädigt|Gelöscht: %s|Autoload gesetzt: %s|Autoload deaktiviert|Alle Optimierungen AN|Optimierungen zurückgesetzt|Script entladen|Config Liste aktualisiert|Discord Link kopiert!|Sr Red|discord.gg/j3TkJh6uYp|Discord Link Kopieren|© 2026 Sr Red|Klicke auf eine Sprache, um die gesamte Oberfläche zu übersetzen.|Sprache auf %s gesetzt|Arsenal erfolgreich geladen|Legit|Normal|Taste|Spiel nicht unterstützt|Keybind Blockiert|Keybind Belegt|K reserviert für Minimieren|%s ist bereits belegt: %s",
    it = "BETAX|Caricamento...|Combattimento|Arma|Movimento|Visivi|Impostazioni|Lingua|Crediti|MIRA|HITBOX|TRIGGERBOT|MISCHIA|RINCOLLO|CADENZA|AUTO|VELOCITÀ|SALTO|ANTI-AFK|ESP|MODULI ESP|AMBIENTE|CREA CONFIG|CONFIG SALVATI|OTTIMIZZAZIONI|ZONA PERICOLO|FONDATORE & DEV|COMUNITÀ|VERSIONE|LINGUE|Silent Headshot|FOV Silent|Aimbot|Modalità Aimbot|FOV Aimbot|Wall Check|Head Expander|Dimensione Testa|Backstab|Triggerbot|Ritardo Trigger|Nessun Rinculo|Rapid Fire|Ricarica Rapida|Insta Ricarica|Auto Shoot|FOV Auto Shoot|Velocità|Valore Velocità|Salto Infinito|Anti-AFK|ESP Giocatore|ESP Box|ESP Nome|ESP Distanza|ESP Vita|ESP Tracer|ESP Punto Testa|Distanza Max|Grafica Bassa|Senza Ombre|Senza Nebbia|Senza Particelle|Nome config + Invio per salvare...|Nessun config salvato.|Carica|Aggiorna Lista|Disattiva Autoload|Boost FPS Max|Ripristina Ottimizzazioni|Scarica Script|Salvato: %s|Caricato: %s|Errore|Salvataggio fallito|Config non trovato|Corrotto|Eliminato: %s|Autoload impostato: %s|Autoload disattivato|Tutte ottimizzazioni ON|Ottimizzazioni ripristinate|Script scaricato|Lista config aggiornata|Link Discord copiato!|Sr Red|discord.gg/j3TkJh6uYp|Copia Link Discord|© 2026 Sr Red|Clicca una lingua per tradurre l'intera interfaccia.|Lingua impostata su %s|Arsenal caricato correttamente|Legit|Normal|Tasto|Gioco non supportato|Keybind Bloccata|Keybind In Uso|K riservata per Minimizzare|%s è già su: %s",
    ru = "BETAX|Загрузка...|Бой|Оружие|Движение|Визуал|Настройки|Язык|Титры|ПРИЦЕЛ|ХИТБОКС|ТРИГГЕРБОТ|БЛИЖНИЙ БОЙ|ОТДАЧА|СКОРОСТРЕЛЬНОСТЬ|АВТО|СКОРОСТЬ|ПРЫЖОК|АНТИ-АФК|ESP|МОДУЛИ ESP|ОКРУЖЕНИЕ|СОЗДАТЬ КОНФИГ|СОХРАНЕННЫЕ КОНФИГИ|ОПТИМИЗАЦИЯ|ОПАСНАЯ ЗОНА|ОСНОВАТЕЛЬ & РАЗРАБ|СООБЩЕСТВО|ВЕРСИЯ|ЯЗЫКИ|Silent Headshot|Silent FOV|Aimbot|Режим Aimbot|FOV Aimbot|Wall Check|Head Expander|Размер головы|Backstab|Triggerbot|Задержка триггера|Без отдачи|Rapid Fire|Быстрая перезарядка|Мгновенная перезарядка|Auto Shoot|FOV Auto Shoot|Скорость|Значение скорости|Бесконечный прыжок|Анти-АФК|ESP игрока|ESP рамка|ESP имя|ESP дистанция|ESP здоровье|ESP трейсер|ESP точка головы|Макс дистанция|Низкая графика|Без теней|Без тумана|Без частиц|Имя конфига + Enter для сохранения...|Конфигов пока нет.|Загрузить|Обновить список|Отключить автозагрузку|Макс буст FPS|Сбросить оптимизации|Выгрузить скрипт|Сохранено: %s|Загружено: %s|Ошибка|Ошибка сохранения|Конфиг не найден|Поврежден|Удалено: %s|Автозагрузка: %s|Автозагрузка отключена|Все оптимизации ВКЛ|Оптимизации сброшены|Скрипт выгружен|Список конфигов обновлен|Ссылка Discord скопирована!|Sr Red|discord.gg/j3TkJh6uYp|Копировать ссылку Discord|© 2026 Sr Red|Нажмите на язык, чтобы перевести весь интерфейс.|Язык установлен: %s|Arsenal успешно загружен|Legit|Normal|Клавиша|Игра не поддерживается|Кейбинд заблокирован|Кейбинд занят|K зарезервирована для сворачивания|%s уже назначена на: %s",
    ja = "BETAX|読み込み中...|戦闘|武器|移動|視覚|設定|言語|クレジット|エイム|ヒットボックス|トリガーボット|近接|リコイル|連射速度|自動|速度|ジャンプ|アンチAFK|ESP|ESPモジュール|環境|設定作成|保存済み設定|最適化|危険ゾーン|開発者|コミュニティ|バージョン|言語一覧|サイレントヘッドショット|サイレントFOV|エイムボット|エイムボットモード|エイムボットFOV|壁チェック|ヘッド拡大|頭サイズ|バックスタブ|トリガーボット|トリガー遅延|リコイルなし|ラピッドファイア|高速リロード|即時リロード|オートシュート|オートシュートFOV|速度|速度値|無限ジャンプ|アンチAFK|プレイヤーESP|ESPボックス|ESP名前|ESP距離|ESP体力|ESPトレーサー|ESP頭ドット|最大距離|低グラフィック|影なし|霧なし|パーティクルなし|設定名 + Enterで保存...|保存された設定はありません。|読み込む|リスト更新|オートロード無効|最大FPSブースト|最適化リセット|スクリプト解除|保存: %s|読み込み: %s|エラー|保存失敗|設定が見つかりません|破損|削除: %s|オートロード設定: %s|オートロード無効|全最適化ON|最適化リセット|スクリプト解除済み|設定リスト更新済み|Discordリンクをコピーしました!|Sr Red|discord.gg/j3TkJh6uYp|Discordリンクをコピー|© 2026 Sr Red|言語をクリックするとUI全体が翻訳されます。|言語を%sに設定|Arsenalの読み込み完了|Legit|Normal|キー|未対応のゲーム|キーバインド禁止|キーバインド使用中|Kは最小化用です|%sは既に割り当て済み: %s",
    ko = "BETAX|로딩 중...|전투|무기|이동|시각|설정|언어|크레딧|에임|히트박스|트리거봇|근접|반동|연사|자동|속도|점프|안티AFK|ESP|ESP 모듈|환경|설정 생성|저장된 설정|최적화|위험 구역|개발자|커뮤니티|버전|언어|사일런트 헤드샷|사일런트 FOV|에임봇|에임봇 모드|에임봇 FOV|벽 체크|헤드 확대|머리 크기|백스탭|트리거봇|트리거 지연|반동 없음|속사|빠른 재장전|즉시 재장전|오토 슛|오토 슛 FOV|속도|속도 값|무한 점프|안티AFK|플레이어 ESP|ESP 박스|ESP 이름|ESP 거리|ESP 체력|ESP 트레이서|ESP 머리점|최대 거리|저사양|그림자 없음|안개 없음|파티클 없음|설정 이름 + Enter로 저장...|저장된 설정 없음.|불러오기|목록 새로고침|오토로드 비활성화|최대 FPS 부스트|최적화 초기화|스크립트 언로드|저장됨: %s|불러옴: %s|오류|저장 실패|설정 없음|손상됨|삭제됨: %s|오토로드 설정: %s|오토로드 비활성화|모든 최적화 ON|최적화 초기화됨|스크립트 언로드됨|설정 목록 갱신됨|디스코드 링크 복사됨!|Sr Red|discord.gg/j3TkJh6uYp|디스코드 링크 복사|© 2026 Sr Red|언어를 클릭하면 전체 UI가 번역됩니다.|언어가 %s로 설정됨|Arsenal 로드 완료|Legit|Normal|키|지원되지 않는 게임|키바인드 차단|키바인드 사용 중|K는 최소화용|%s는 이미 할당됨: %s",
    zh = "BETAX|加载中...|战斗|武器|移动|视觉|设置|语言|鸣谢|瞄准|碰撞箱|触发机器人|近战|后坐力|射速|自动|速度|跳跃|防挂机|ESP|ESP模块|环境|创建配置|已保存配置|优化|危险区域|开发者|社区|版本|语言列表|静默爆头|静默FOV|自瞄|自瞄模式|自瞄FOV|墙体检测|头部扩大|头部大小|背刺|触发机器人|触发延迟|无后坐力|快速射击|快速换弹|瞬间换弹|自动射击|自动射击FOV|速度|速度值|无限跳跃|防挂机|玩家ESP|ESP方框|ESP名称|ESP距离|ESP血量|ESP追踪线|ESP头点|最大距离|低画质|无阴影|无雾|无粒子|配置名 + Enter保存...|暂无保存的配置。|加载|刷新列表|禁用自动加载|最大FPS提升|重置优化|卸载脚本|已保存: %s|已加载: %s|错误|保存失败|找不到配置|损坏|已删除: %s|自动加载: %s|自动加载已禁用|所有优化开启|优化已重置|脚本已卸载|配置列表已刷新|Discord链接已复制!|Sr Red|discord.gg/j3TkJh6uYp|复制Discord链接|© 2026 Sr Red|点击语言即可翻译整个界面。|语言已设为 %s|Arsenal 加载成功|Legit|Normal|按键|不支持的游戏|按键绑定被阻止|按键已被使用|K保留用于最小化|%s 已绑定到: %s",
    zht = "BETAX|載入中...|戰鬥|武器|移動|視覺|設定|語言|鳴謝|瞄準|碰撞箱|觸發機器人|近戰|後座力|射速|自動|速度|跳躍|防掛機|ESP|ESP模組|環境|建立設定|已儲存設定|最佳化|危險區域|開發者|社群|版本|語言列表|靜默爆頭|靜默FOV|自瞄|自瞄模式|自瞄FOV|牆體檢測|頭部擴大|頭部大小|背刺|觸發機器人|觸發延遲|無後座力|快速射擊|快速換彈|瞬間換彈|自動射擊|自動射擊FOV|速度|速度值|無限跳躍|防掛機|玩家ESP|ESP方框|ESP名稱|ESP距離|ESP血量|ESP追蹤線|ESP頭點|最大距離|低畫質|無陰影|無霧|無粒子|設定名 + Enter儲存...|尚無儲存的設定。|載入|重新整理列表|停用自動載入|最大FPS提升|重設最佳化|卸載腳本|已儲存: %s|已載入: %s|錯誤|儲存失敗|找不到設定|損壞|已刪除: %s|自動載入: %s|自動載入已停用|所有最佳化開啟|最佳化已重設|腳本已卸載|設定列表已更新|Discord連結已複製!|Sr Red|discord.gg/j3TkJh6uYp|複製Discord連結|© 2026 Sr Red|點擊語言即可翻譯整個介面。|語言已設為 %s|Arsenal 載入成功|Legit|Normal|按鍵|不支援的遊戲|按鍵綁定被阻止|按鍵已被使用|K保留用於最小化|%s 已綁定到: %s",
    tr = "BETAX|Yükleniyor...|Savaş|Silah|Hareket|Görsel|Ayarlar|Dil|Krediler|NİŞAN|HITBOX|TRIGGERBOT|YAKIN DÖVÜŞ|GERİ TEPME|ATIŞ HIZI|OTO|HIZ|ZIPLAMA|ANTI-AFK|ESP|ESP MODÜLLERİ|ORTAM|CONFIG OLUŞTUR|KAYITLI CONFIGLER|OPTİMİZASYON|TEHLİKE BÖLGESİ|KURUCU & GELİŞTİRİCİ|TOPLULUK|SÜRÜM|DİLLER|Silent Headshot|Silent FOV|Aimbot|Aimbot Modu|Aimbot FOV|Wall Check|Head Expander|Kafa Boyutu|Backstab|Triggerbot|Trigger Gecikmesi|Geri Tepme Yok|Rapid Fire|Hızlı Şarjör|Anında Şarjör|Auto Shoot|Auto Shoot FOV|Hız|Hız Değeri|Sonsuz Zıplama|Anti-AFK|Oyuncu ESP|ESP Kutu|ESP İsim|ESP Mesafe|ESP Can|ESP İz|ESP Kafa Noktası|Maks Mesafe|Düşük Grafik|Gölge Yok|Sis Yok|Parçacık Yok|Config adı + Enter ile kaydet...|Henüz kayıtlı config yok.|Yükle|Listeyi Yenile|Autoload Kapat|Maks FPS Boost|Optimizasyonları Sıfırla|Scripti Kaldır|Kaydedildi: %s|Yüklendi: %s|Hata|Kaydetme başarısız|Config bulunamadı|Bozuk|Silindi: %s|Autoload ayarlandı: %s|Autoload kapatıldı|Tüm optimizasyonlar AÇIK|Optimizasyonlar sıfırlandı|Script kaldırıldı|Config listesi güncellendi|Discord linki kopyalandı!|Sr Red|discord.gg/j3TkJh6uYp|Discord Linkini Kopyala|© 2026 Sr Red|Tüm arayüzü çevirmek için bir dil seçin.|Dil %s olarak ayarlandı|Arsenal başarıyla yüklendi|Legit|Normal|Tuş|Desteklenmeyen oyun|Keybind Engellendi|Keybind Kullanımda|K küçültme için ayrıldı|%s zaten şurada: %s",
    pl = "BETAX|Ładowanie...|Walka|Broń|Ruch|Wizualne|Ustawienia|Język|Kredyty|CELOWANIE|HITBOX|TRIGGERBOT|WRĘCZ|ODRZUT|SZYBKOŚĆ STRZAŁU|AUTO|PRĘDKOŚĆ|SKOK|ANTI-AFK|ESP|MODUŁY ESP|ŚRODOWISKO|UTWÓRZ CONFIG|ZAPISANE CONFIGI|OPTYMALIZACJA|STREFA ZAGROŻENIA|ZAŁOŻYCIEL & DEV|SPOŁECZNOŚĆ|WERSJA|JĘZYKI|Silent Headshot|Silent FOV|Aimbot|Tryb Aimbot|Aimbot FOV|Wall Check|Head Expander|Rozmiar Głowy|Backstab|Triggerbot|Opóźnienie Triggera|Brak Odrzutu|Rapid Fire|Szybki Reload|Natychmiastowy Reload|Auto Shoot|Auto Shoot FOV|Prędkość|Wartość Prędkości|Nieskończony Skok|Anti-AFK|ESP Gracza|ESP Box|ESP Nazwa|ESP Odległość|ESP Życie|ESP Tracer|ESP Punkt Głowy|Maks Odległość|Niska Grafika|Brak Cieni|Brak Mgły|Brak Cząstek|Nazwa config + Enter aby zapisać...|Brak zapisanych configów.|Wczytaj|Odśwież Listę|Wyłącz Autoload|Maks Boost FPS|Reset Optymalizacji|Wyładuj Script|Zapisano: %s|Wczytano: %s|Błąd|Nie udało się zapisać|Nie znaleziono configu|Uszkodzony|Usunięto: %s|Autoload ustawiony: %s|Autoload wyłączony|Wszystkie optymalizacje ON|Optymalizacje zresetowane|Script wyładowany|Lista configów zaktualizowana|Link Discord skopiowany!|Sr Red|discord.gg/j3TkJh6uYp|Kopiuj Link Discord|© 2026 Sr Red|Kliknij język, aby przetłumaczyć cały interfejs.|Język ustawiony na %s|Arsenal załadowany pomyślnie|Legit|Normal|Klawisz|Gra nieobsługiwana|Keybind Zablokowany|Keybind W UŻYCIU|K zarezerwowane dla Minimalizacji|%s jest już przypisane do: %s",
    nl = "BETAX|Laden...|Gevecht|Wapen|Beweging|Visueel|Instellingen|Taal|Credits|RICHTEN|HITBOX|TRIGGERBOT|NABIJ|TERUGSLAG|VUURSNELHEID|AUTO|SNELHEID|SPRONG|ANTI-AFK|ESP|ESP MODULES|OMGEVING|CONFIG MAKEN|OPGESLAGEN CONFIGS|OPTIMALISATIE|GEVARENZONE|OPRICHTER & DEV|COMMUNITY|VERSIE|TALEN|Silent Headshot|Silent FOV|Aimbot|Aimbot Modus|Aimbot FOV|Wall Check|Head Expander|Hoofdgrootte|Backstab|Triggerbot|Trigger Vertraging|Geen Terugslag|Rapid Fire|Snel Herladen|Direct Herladen|Auto Shoot|Auto Shoot FOV|Snelheid|Snelheidswaarde|Oneindige Sprong|Anti-AFK|Speler ESP|ESP Box|ESP Naam|ESP Afstand|ESP Gezondheid|ESP Tracer|ESP Hoofdpunt|Max Afstand|Lage Graphics|Geen Schaduwen|Geen Mist|Geen Deeltjes|Config naam + Enter om op te slaan...|Nog geen configs opgeslagen.|Laden|Lijst Vernieuwen|Autoload Uitschakelen|Max FPS Boost|Optimalisaties Resetten|Script Ontladen|Opgeslagen: %s|Geladen: %s|Fout|Opslaan mislukt|Config niet gevonden|Beschadigd|Verwijderd: %s|Autoload ingesteld: %s|Autoload uitgeschakeld|Alle optimalisaties AAN|Optimalisaties gereset|Script ontladen|Config lijst bijgewerkt|Discord link gekopieerd!|Sr Red|discord.gg/j3TkJh6uYp|Kopieer Discord Link|© 2026 Sr Red|Klik op een taal om de hele interface te vertalen.|Taal ingesteld op %s|Arsenal succesvol geladen|Legit|Normal|Toets|Game niet ondersteund|Keybind Geblokkeerd|Keybind In Gebruik|K gereserveerd voor Minimaliseren|%s is al gebonden aan: %s",
    sv = "BETAX|Laddar...|Strid|Vapen|Rörelse|Visuellt|Inställningar|Språk|Credits|SIKTA|HITBOX|TRIGGERBOT|NÄRSTRID|REKYL|ELDRATE|AUTO|HASTIGHET|HOPP|ANTI-AFK|ESP|ESP MODULER|MILJÖ|SKAPA CONFIG|SPARADE CONFIGS|OPTIMERING|FARZON|GRUNDARE & DEV|GEMENSKAP|VERSION|SPRÅK|Silent Headshot|Silent FOV|Aimbot|Aimbot Läge|Aimbot FOV|Wall Check|Head Expander|Huvudstorlek|Backstab|Triggerbot|Trigger Fördröjning|Ingen Rekyl|Rapid Fire|Snabb Omladdning|Direkt Omladdning|Auto Shoot|Auto Shoot FOV|Hastighet|Hastighetsvärde|Oändligt Hopp|Anti-AFK|Spelare ESP|ESP Box|ESP Namn|ESP Avstånd|ESP Hälsa|ESP Tracer|ESP Huvudpunkt|Max Avstånd|Låg Grafik|Inga Skuggor|Ingen Dimma|Inga Partiklar|Config namn + Enter för att spara...|Inga sparade configs än.|Ladda|Uppdatera Lista|Inaktivera Autoload|Max FPS Boost|Återställ Optimeringar|Ladda Ur Script|Sparat: %s|Laddat: %s|Fel|Kunde inte spara|Config hittades inte|Korrupt|Borttaget: %s|Autoload inställt: %s|Autoload inaktiverat|Alla optimeringar PÅ|Optimeringar återställda|Script ur laddat|Config lista uppdaterad|Discord länk kopierad!|Sr Red|discord.gg/j3TkJh6uYp|Kopiera Discord Länk|© 2026 Sr Red|Klicka på ett språk för att översätta hela gränssnittet.|Språk inställt på %s|Arsenal laddat framgångsrikt|Legit|Normal|Tangent|Spelet stöds inte|Keybind Blockerad|Keybind Används|K reserverad för Minimera|%s är redan bunden till: %s",
    id = "BETAX|Memuat...|Tempur|Senjata|Gerakan|Visual|Pengaturan|Bahasa|Kredit|BIDIK|HITBOX|TRIGGERBOT|JARAK DEKAT|RECOIL|KECEPATAN TEMBAK|AUTO|KECEPATAN|LOMPAT|ANTI-AFK|ESP|MODUL ESP|LINGKUNGAN|BUAT CONFIG|CONFIG TERSIMPAN|OPTIMASI|ZONA BAHAYA|PENDIRI & DEV|KOMUNITAS|VERSI|BAHASA|Silent Headshot|Silent FOV|Aimbot|Mode Aimbot|Aimbot FOV|Wall Check|Head Expander|Ukuran Kepala|Backstab|Triggerbot|Jeda Trigger|Tanpa Recoil|Rapid Fire|Reload Cepat|Insta Reload|Auto Shoot|Auto Shoot FOV|Kecepatan|Nilai Kecepatan|Lompat Tak Terbatas|Anti-AFK|ESP Pemain|ESP Kotak|ESP Nama|ESP Jarak|ESP Kesehatan|ESP Tracer|ESP Titik Kepala|Jarak Maks|Grafik Rendah|Tanpa Bayangan|Tanpa Kabut|Tanpa Partikel|Nama config + Enter untuk simpan...|Belum ada config tersimpan.|Muat|Segarkan Daftar|Nonaktifkan Autoload|Boost FPS Maks|Reset Optimasi|Unload Script|Tersimpan: %s|Dimuat: %s|Kesalahan|Gagal menyimpan|Config tidak ditemukan|Rusak|Dihapus: %s|Autoload diatur: %s|Autoload dinonaktifkan|Semua optimasi ON|Optimasi direset|Script di-unload|Daftar config diperbarui|Link Discord disalin!|Sr Red|discord.gg/j3TkJh6uYp|Salin Link Discord|© 2026 Sr Red|Klik bahasa untuk menerjemahkan seluruh antarmuka.|Bahasa diatur ke %s|Arsenal berhasil dimuat|Legit|Normal|Tombol|Game tidak didukung|Keybind Diblokir|Keybind Digunakan|K dicadangkan untuk Minimize|%s sudah terikat ke: %s",
    vi = "BETAX|Đang tải...|Chiến đấu|Vũ khí|Di chuyển|Hình ảnh|Cài đặt|Ngôn ngữ|Ghi công|NGẮM|HITBOX|TRIGGERBOT|CẬN CHIẾN|GIẬT|TỐC ĐỘ BẮN|TỰ ĐỘNG|TỐC ĐỘ|NHẢY|CHỐNG AFK|ESP|MÔ-ĐUN ESP|MÔI TRƯỜNG|TẠO CONFIG|CONFIG ĐÃ LƯU|TỐI ƯU|VÙNG NGUY HIỂM|NHÀ PHÁT TRIỂN|CỘNG ĐỒNG|PHIÊN BẢN|NGÔN NGỮ|Silent Headshot|Silent FOV|Aimbot|Chế độ Aimbot|Aimbot FOV|Wall Check|Head Expander|Kích thước đầu|Backstab|Triggerbot|Độ trễ Trigger|Không giật|Rapid Fire|Nạp nhanh|Nạp tức thì|Auto Shoot|Auto Shoot FOV|Tốc độ|Giá trị tốc độ|Nhảy vô hạn|Chống AFK|ESP người chơi|ESP khung|ESP tên|ESP khoảng cách|ESP máu|ESP tracer|ESP điểm đầu|Khoảng cách tối đa|Đồ họa thấp|Không bóng|Không sương mù|Không hạt|Tên config + Enter để lưu...|Chưa có config nào.|Tải|Làm mới danh sách|Tắt Autoload|Tăng FPS tối đa|Đặt lại tối ưu|Gỡ script|Đã lưu: %s|Đã tải: %s|Lỗi|Lưu thất bại|Không tìm thấy config|Bị hỏng|Đã xóa: %s|Autoload đã đặt: %s|Autoload đã tắt|Tất cả tối ưu BẬT|Đã đặt lại tối ưu|Script đã gỡ|Danh sách config đã cập nhật|Đã sao chép link Discord!|Sr Red|discord.gg/j3TkJh6uYp|Sao chép Link Discord|© 2026 Sr Red|Nhấn vào ngôn ngữ để dịch toàn bộ giao diện.|Đã đặt ngôn ngữ: %s|Arsenal đã tải thành công|Legit|Normal|Phím|Game không được hỗ trợ|Keybind bị chặn|Keybind đang dùng|K dành cho thu nhỏ|%s đã gán cho: %s",
    th = "BETAX|กำลังโหลด...|การต่อสู้|อาวุธ|การเคลื่อนที่|ภาพ|การตั้งค่า|ภาษา|เครดิต|เล็ง|HITBOX|TRIGGERBOT|ระยะประชิด|แรงถีบ|อัตราการยิง|ออโต้|ความเร็ว|กระโดด|ANTI-AFK|ESP|โมดูล ESP|สภาพแวดล้อม|สร้าง CONFIG|CONFIG ที่บันทึก|การปรับแต่ง|โซนอันตราย|ผู้พัฒนา|ชุมชน|เวอร์ชัน|ภาษา|Silent Headshot|Silent FOV|Aimbot|โหมด Aimbot|Aimbot FOV|Wall Check|Head Expander|ขนาดหัว|Backstab|Triggerbot|ดีเลย์ Trigger|ไม่มีแรงถีบ|Rapid Fire|รีโหลดเร็ว|รีโหลดทันที|Auto Shoot|Auto Shoot FOV|ความเร็ว|ค่าความเร็ว|กระโดดไม่จำกัด|ANTI-AFK|ESP ผู้เล่น|ESP กล่อง|ESP ชื่อ|ESP ระยะ|ESP เลือด|ESP เส้น|ESP จุดหัว|ระยะสูงสุด|กราฟิกต่ำ|ไม่มีเงา|ไม่มีหมอก|ไม่มีอนุภาค|ชื่อ config + Enter เพื่อบันทึก...|ยังไม่มี config ที่บันทึก|โหลด|รีเฟรชรายการ|ปิด Autoload|เพิ่ม FPS สูงสุด|รีเซ็ตการปรับแต่ง|ยกเลิกสคริปต์|บันทึก: %s|โหลด: %s|ข้อผิดพลาด|บันทึกไม่สำเร็จ|ไม่พบ config|เสียหาย|ลบ: %s|ตั้ง Autoload: %s|ปิด Autoload|ปรับแต่งทั้งหมดเปิด|รีเซ็ตการปรับแต่ง|ยกเลิกสคริปต์แล้ว|อัปเดตรายการ config|คัดลอกลิงก์ Discord แล้ว!|Sr Red|discord.gg/j3TkJh6uYp|คัดลอกลิงก์ Discord|© 2026 Sr Red|คลิกภาษาเพื่อแปลอินเทอร์เฟซทั้งหมด|ตั้งภาษาเป็น %s|โหลด Arsenal สำเร็จ|Legit|Normal|ปุ่ม|เกมไม่รองรับ|Keybind ถูกบล็อก|Keybind ถูกใช้|K สำหรับย่อ|%s ถูกผูกกับ: %s",
    ar = "BETAX|جار التحميل...|قتال|سلاح|حركة|مرئيات|إعدادات|لغة|شكر|تصويب|HITBOX|TRIGGERBOT|قتال قريب|ارتداد|معدل النار|تلقائي|سرعة|قفز|مكافحة AFK|ESP|وحدات ESP|بيئة|إنشاء CONFIG|CONFIGS المحفوظة|تحسينات|منطقة خطر|المطور|المجتمع|الإصدار|اللغات|Silent Headshot|Silent FOV|Aimbot|وضع Aimbot|Aimbot FOV|Wall Check|Head Expander|حجم الرأس|Backstab|Triggerbot|تأخير Trigger|بدون ارتداد|Rapid Fire|إعادة تحميل سريعة|إعادة تحميل فورية|Auto Shoot|Auto Shoot FOV|السرعة|قيمة السرعة|قفز لا نهائي|مكافحة AFK|ESP اللاعب|ESP صندوق|ESP اسم|ESP مسافة|ESP صحة|ESP خط|ESP نقطة الرأس|أقصى مسافة|رسومات منخفضة|بدون ظلال|بدون ضباب|بدون جزيئات|اسم config + Enter للحفظ...|لا توجد configs محفوظة.|تحميل|تحديث القائمة|تعطيل Autoload|أقصى تعزيز FPS|إعادة تحسينات|إلغاء تحميل السكريبت|تم الحفظ: %s|تم التحميل: %s|خطأ|فشل الحفظ|config غير موجود|تالف|تم الحذف: %s|تم تعيين Autoload: %s|تم تعطيل Autoload|كل التحسينات مفعلة|تم إعادة التحسينات|تم إلغاء تحميل السكريبت|تم تحديث قائمة config|تم نسخ رابط Discord!|Sr Red|discord.gg/j3TkJh6uYp|نسخ رابط Discord|© 2026 Sr Red|انقر على لغة لترجمة الواجهة بالكامل.|تم تعيين اللغة إلى %s|تم تحميل Arsenal بنجاح|Legit|Normal|مفتاح|اللعبة غير مدعومة|Keybind محظور|Keybind مستخدم|K مخصصة للتصغير|%s مرتبط بالفعل بـ: %s",
    hi = "BETAX|लोड हो रहा है...|लड़ाई|हथियार|गति|दृश्य|सेटिंग्स|भाषा|क्रेडिट|निशाना|HITBOX|TRIGGERBOT|मेली|रिकॉइल|फायर रेट|ऑटो|गति|कूद|ANTI-AFK|ESP|ESP मॉड्यूल|वातावरण|CONFIG बनाएं|सेव किए CONFIG|अनुकूलन|खतरा क्षेत्र|डेवलपर|समुदाय|संस्करण|भाषाएं|Silent Headshot|Silent FOV|Aimbot|Aimbot मोड|Aimbot FOV|Wall Check|Head Expander|सिर का आकार|Backstab|Triggerbot|Trigger देरी|बिना रिकॉइल|Rapid Fire|तेज़ रीलोड|तुरंत रीलोड|Auto Shoot|Auto Shoot FOV|गति|गति मान|अनंत कूद|ANTI-AFK|खिलाड़ी ESP|ESP बॉक्स|ESP नाम|ESP दूरी|ESP हेल्थ|ESP ट्रेसर|ESP हेड डॉट|अधिकतम दूरी|कम ग्राफिक्स|बिना छाया|बिना कोहरा|बिना कण|Config नाम + Enter से सेव करें...|अभी कोई config सेव नहीं है।|लोड करें|सूची रीफ्रेश करें|Autoload बंद करें|अधिकतम FPS बूस्ट|अनुकूलन रीसेट करें|स्क्रिप्ट अनलोड करें|सेव हुआ: %s|लोड हुआ: %s|त्रुटि|सेव विफल|Config नहीं मिला|क्षतिग्रस्त|हटाया गया: %s|Autoload सेट: %s|Autoload बंद|सभी अनुकूलन ON|अनुकूलन रीसेट|स्क्रिप्ट अनलोड हुआ|Config सूची अपडेट हुई|Discord लिंक कॉपी हुआ!|Sr Red|discord.gg/j3TkJh6uYp|Discord लिंक कॉपी करें|© 2026 Sr Red|पूरे इंटरफ़ेस को अनुवाद करने के लिए भाषा पर क्लिक करें।|भाषा %s पर सेट हुई|Arsenal सफलतापूर्वक लोड हुआ|Legit|Normal|कुंजी|असमर्थित गेम|Keybind अवरुद्ध|Keybind उपयोग में|K न्यूनतम करने के लिए आरक्षित|%s पहले से बंधा है: %s",
}

local function splitRaw(raw)
    local t, start = {}, 1
    while true do
        local p = raw:find("|", start, true)
        if not p then
            table.insert(t, raw:sub(start))
            break
        end
        table.insert(t, raw:sub(start, p - 1))
        start = p + 1
    end
    return t
end

local parsed = {}
for code, raw in pairs(LOCALES) do parsed[code] = splitRaw(raw) end

local LANG_LIST = {
    { code = "en", name = "English" }, { code = "pt", name = "Português (Brasil)" },
    { code = "es", name = "Español" }, { code = "fr", name = "Français" },
    { code = "de", name = "Deutsch" }, { code = "it", name = "Italiano" },
    { code = "ru", name = "Русский" }, { code = "ja", name = "日本語" },
    { code = "ko", name = "한국어" }, { code = "zh", name = "中文 (简体)" },
    { code = "zht", name = "中文 (繁體)" }, { code = "tr", name = "Türkçe" },
    { code = "pl", name = "Polski" }, { code = "nl", name = "Nederlands" },
    { code = "sv", name = "Svenska" }, { code = "id", name = "Bahasa Indonesia" },
    { code = "vi", name = "Tiếng Việt" }, { code = "th", name = "ไทย" },
    { code = "ar", name = "العربية" }, { code = "hi", name = "हिन्दी" },
}

local UI = {
    Theme = Theme,
    Languages = LANG_LIST,
    currentLang = "en",
    _textUpdaters = {},
    _languageCallbacks = {},
    _gui = nil,
    _window = nil,
}
local activeNotifs = {}

local function corner(parent, radius)
    local c = Instance.new("UICorner", parent)
    c.CornerRadius = UDim.new(0, radius)
    return c
end

function UI.tr(key, ...)
    local idx = INDEX[key]
    if not idx then return key end
    local arr = parsed[UI.currentLang] or parsed.en
    local val = arr[idx]
    if not val or val == "" then val = parsed.en[idx] or key end
    if select("#", ...) > 0 then
        local ok, res = pcall(string.format, val, ...)
        if ok then return res end
    end
    return val
end

function UI:getLanguageName(code)
    for _, l in ipairs(LANG_LIST) do
        if l.code == code then return l.name end
    end
    return code
end

function UI:registerUpdater(fn)
    self._textUpdaters = self._textUpdaters or {}
    table.insert(self._textUpdaters, fn)
end

function UI:onLanguageChanged(fn)
    self._languageCallbacks = self._languageCallbacks or {}
    table.insert(self._languageCallbacks, fn)
end

function UI:setLanguage(code)
    if not parsed[code] then code = "en" end
    self.currentLang = code
    self._textUpdaters = self._textUpdaters or {}
    self._languageCallbacks = self._languageCallbacks or {}
    for _, fn in ipairs(self._textUpdaters) do pcall(fn) end
    for _, fn in ipairs(self._languageCallbacks) do pcall(fn) end
end

local function pushNotify(gui, title, content, duration, typeStr)
    if not gui then return end
    duration = duration or 4
    local idx = #activeNotifs
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 280, 0, 66)
    frame.Position = UDim2.new(1, 20, 0, 80 + idx * 76)
    frame.BackgroundColor3 = Theme.Surface
    frame.BorderSizePixel = 0
    frame.ZIndex = 999
    frame.Parent = gui
    corner(frame, 10)

    local color = Theme.Warning
    if typeStr == "error" then color = Theme.Danger
    elseif typeStr == "success" then color = Theme.Success
    elseif typeStr == "info" then color = Theme.Info end

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = color
    stroke.Thickness = 1.5
    stroke.Transparency = 0.2

    local t = Instance.new("TextLabel", frame)
    t.Size = UDim2.new(1, -20, 0, 22)
    t.Position = UDim2.new(0, 12, 0, 8)
    t.BackgroundTransparency = 1
    t.Font = Theme.FontBold
    t.TextSize = 12
    t.TextColor3 = color
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = tostring(title)
    t.ZIndex = 1000

    local c = Instance.new("TextLabel", frame)
    c.Size = UDim2.new(1, -20, 0, 32)
    c.Position = UDim2.new(0, 12, 0, 28)
    c.BackgroundTransparency = 1
    c.Font = Theme.Font
    c.TextSize = 10
    c.TextColor3 = Theme.Text
    c.TextXAlignment = Enum.TextXAlignment.Left
    c.TextWrapped = true
    c.Text = tostring(content)
    c.ZIndex = 1000

    table.insert(activeNotifs, frame)
    TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = UDim2.new(1, -300, 0, 80 + idx * 76) }):Play()
    task.delay(duration, function()
        for i, n in ipairs(activeNotifs) do
            if n == frame then table.remove(activeNotifs, i); break end
        end
        if not frame or not frame.Parent then return end
        TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Position = UDim2.new(1, 20, 0, frame.Position.Y.Offset) }):Play()
        task.wait(0.3)
        if frame and frame.Parent then frame:Destroy() end
    end)
end

function UI:ShowError(sourceFile, errMsg)
    local msg = tostring(errMsg or "Unknown error")
    local firstLine = msg
    local nl = msg:find("\n")
    if nl then firstLine = msg:sub(1, nl - 1) end
    local title = "Error in " .. tostring(sourceFile or "Unknown File")
    warn("[BetaX] " .. title .. ": " .. msg)
    if self._gui then
        pushNotify(self._gui, title, firstLine, 10, "error")
    end
    if self._window and self._window.setSubtitle then
        pcall(function()
            self._window:setSubtitle("Error: " .. tostring(sourceFile))
        end)
    end
end

function UI:CreateWindow(opts)
    opts = opts or {}
    self._textUpdaters = {}
    self._languageCallbacks = {}

    local old = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BetaX"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    self._gui = gui

    local Window = {
        gui = gui,
        tabs = {},
        handles = {},
        featureSetters = {},
        minimized = false,
        drag = nil,
        connections = {},
        toggleKey = opts.ToggleKey or Enum.KeyCode.K,
    }
    self._window = Window

    local frame = Instance.new("Frame", gui)
    frame.Name = "Main"
    frame.Size = UDim2.new(0, 580, 0, 440)
    frame.Position = UDim2.new(0.5, -290, 0.5, -220)
    frame.BackgroundColor3 = Theme.Bg
    frame.BorderSizePixel = 0
    corner(frame, 12)
    Window.frame = frame

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Theme.Border
    stroke.Thickness = 1
    stroke.Transparency = 0.4

    local header = Instance.new("Frame", frame)
    header.Size = UDim2.new(1, 0, 0, 46)
    header.BackgroundColor3 = Theme.Surface
    header.BorderSizePixel = 0
    header.Active = true
    corner(header, 12)

    local fix = Instance.new("Frame", header)
    fix.Size = UDim2.new(1, 0, 0, 12)
    fix.Position = UDim2.new(0, 0, 1, -12)
    fix.BackgroundColor3 = Theme.Surface
    fix.BorderSizePixel = 0

    local title = Instance.new("TextLabel", header)
    title.Size = UDim2.new(1, -100, 0, 22)
    title.Position = UDim2.new(0, 18, 0, 4)
    title.BackgroundTransparency = 1
    title.Font = Theme.FontBold
    title.TextColor3 = Theme.Primary
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Active = true
    UI:registerUpdater(function() title.Text = UI.tr("window_title") end)
    title.Text = UI.tr("window_title")

    local sub = Instance.new("TextLabel", header)
    sub.Size = UDim2.new(1, -100, 0, 18)
    sub.Position = UDim2.new(0, 18, 0, 22)
    sub.BackgroundTransparency = 1
    sub.Font = Theme.Font
    sub.Text = UI.tr("loading")
    sub.TextColor3 = Theme.TextDim
    sub.TextSize = 11
    sub.TextXAlignment = Enum.TextXAlignment.Left
    Window.subtitle = sub
    Window.subtitleKey = "loading"

    UI:registerUpdater(function()
        if Window.subtitleKey then sub.Text = UI.tr(Window.subtitleKey) end
    end)

    local minBtn = Instance.new("TextButton", header)
    minBtn.Size = UDim2.new(0, 30, 0, 30)
    minBtn.Position = UDim2.new(1, -40, 0.5, -15)
    minBtn.BackgroundColor3 = Theme.Surface2
    minBtn.Text = "-"
    minBtn.Font = Theme.FontBold
    minBtn.TextSize = 18
    minBtn.TextColor3 = Theme.Text
    minBtn.AutoButtonColor = false
    corner(minBtn, 6)

    local sidebar = Instance.new("Frame", frame)
    sidebar.Size = UDim2.new(0, 135, 1, -60)
    sidebar.Position = UDim2.new(0, 10, 0, 54)
    sidebar.BackgroundColor3 = Theme.Surface
    sidebar.BorderSizePixel = 0
    corner(sidebar, 10)

    local content = Instance.new("Frame", frame)
    content.Size = UDim2.new(1, -165, 1, -64)
    content.Position = UDim2.new(0, 155, 0, 54)
    content.BackgroundTransparency = 1

    function Window:setSubtitle(text)
        self.subtitleKey = nil
        if self.subtitle then self.subtitle.Text = text end
    end

    function Window:setMinimized(v)
        self.minimized = v
        sidebar.Visible = not v
        content.Visible = not v
        frame.Size = v and UDim2.new(0, 580, 0, 46) or UDim2.new(0, 580, 0, 440)
    end

    function Window:Notify(t, c, d, typeStr)
        pushNotify(gui, t, c, d, typeStr)
    end

    function Window:Destroy()
        for _, conn in ipairs(self.connections) do pcall(function() conn:Disconnect() end) end
        self.connections = {}
        for _, n in ipairs(activeNotifs) do if n and n.Parent then n:Destroy() end end
        activeNotifs = {}
        if gui then gui:Destroy() end
        UI._gui = nil
        UI._window = nil
    end

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            Window.drag = { start = input.Position, frameStart = frame.Position }
        end
    end)

    table.insert(Window.connections, UserInputService.InputChanged:Connect(function(input)
        if not Window.drag then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - Window.drag.start
            frame.Position = UDim2.new(
                Window.drag.frameStart.X.Scale, Window.drag.frameStart.X.Offset + d.X,
                Window.drag.frameStart.Y.Scale, Window.drag.frameStart.Y.Offset + d.Y
            )
        end
    end))

    table.insert(Window.connections, UserInputService.InputEnded:Connect(function(input)
        if not Window.drag then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            Window.drag = nil
        end
    end))

    table.insert(Window.connections, UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Window.toggleKey then
            Window:setMinimized(not Window.minimized)
        end
    end))

    minBtn.MouseButton1Click:Connect(function() Window:setMinimized(not Window.minimized) end)

    function Window:CreateTab(nameKey, icon)
        local tab = {
            nameKey = nameKey,
            window = self,
            connections = self.connections,
        }
        local btn = Instance.new("TextButton", sidebar)
        btn.Size = UDim2.new(1, -16, 0, 36)
        btn.Position = UDim2.new(0, 8, 0, 8 + #self.tabs * 42)
        btn.BackgroundColor3 = Theme.Surface
        btn.BorderSizePixel = 0
        btn.Font = Theme.Font
        btn.TextColor3 = Theme.TextDim
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.AutoButtonColor = false
        corner(btn, 8)
        UI:registerUpdater(function() btn.Text = "  " .. (icon or "") .. "   " .. UI.tr(nameKey) end)
        btn.Text = "  " .. (icon or "") .. "   " .. UI.tr(nameKey)

        local container = Instance.new("ScrollingFrame", content)
        container.Size = UDim2.new(1, 0, 1, 0)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.CanvasSize = UDim2.new(0, 0, 0, 0)
        container.AutomaticCanvasSize = Enum.AutomaticSize.Y
        container.ScrollBarThickness = 4
        container.ScrollBarImageColor3 = Theme.Primary
        container.ScrollBarImageTransparency = 0.4
        container.Visible = false

        local layout = Instance.new("UIListLayout", container)
        layout.FillDirection = Enum.FillDirection.Vertical
        layout.Padding = UDim.new(0, 6)

        local pad = Instance.new("Frame", container)
        pad.Size = UDim2.new(1, 0, 0, 8)
        pad.BackgroundTransparency = 1

        tab.btn = btn
        tab.container = container

        local function activate()
            for _, t in ipairs(self.tabs) do
                t.container.Visible = false
                t.btn.BackgroundColor3 = Theme.Surface
                t.btn.TextColor3 = Theme.TextDim
            end
            container.Visible = true
            btn.BackgroundColor3 = Theme.Primary
            btn.TextColor3 = Theme.Text
        end

        btn.MouseButton1Click:Connect(activate)
        table.insert(self.tabs, tab)
        if #self.tabs == 1 then activate() end

        function tab:CreateSection(titleKey)
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -10, 0, 22)
            holder.BackgroundTransparency = 1
            local lbl = Instance.new("TextLabel", holder)
            lbl.Size = UDim2.new(1, -8, 1, 0)
            lbl.Position = UDim2.new(0, 4, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Font = Theme.FontBold
            lbl.TextSize = 11
            lbl.TextColor3 = Theme.Primary
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            UI:registerUpdater(function() lbl.Text = UI.tr(titleKey):upper() end)
            lbl.Text = UI.tr(titleKey):upper()
            return holder
        end

        function tab:CreateLabel(cfg, color)
            local lbl = Instance.new("TextLabel", container)
            lbl.Size = UDim2.new(1, -10, 0, 20)
            lbl.BackgroundTransparency = 1
            lbl.Font = Theme.Font
            lbl.TextSize = 11
            lbl.TextColor3 = (type(cfg) == "table" and cfg.Color) or color or Theme.TextDim
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            if type(cfg) == "table" and cfg.TextKey then
                UI:registerUpdater(function() lbl.Text = UI.tr(cfg.TextKey) end)
                lbl.Text = UI.tr(cfg.TextKey)
            elseif type(cfg) == "table" and cfg.Text then
                lbl.Text = tostring(cfg.Text)
            else
                lbl.Text = tostring(cfg or "")
            end
            return lbl
        end

        function tab:CreateToggle(cfg)
            cfg = cfg or {}
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -10, 0, 38)
            holder.BackgroundColor3 = Theme.Surface
            holder.BorderSizePixel = 0
            corner(holder, 6)

            local titleLbl = Instance.new("TextLabel", holder)
            titleLbl.Size = UDim2.new(0.55, 0, 1, 0)
            titleLbl.Position = UDim2.new(0, 10, 0, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Font = Theme.Font
            titleLbl.TextSize = 12
            titleLbl.TextColor3 = Theme.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left

            local keyBtn = Instance.new("TextButton", holder)
            keyBtn.Size = UDim2.new(0, 42, 0, 22)
            keyBtn.Position = UDim2.new(1, -96, 0.5, -11)
            keyBtn.Font = Theme.FontBold
            keyBtn.TextSize = 10
            keyBtn.TextColor3 = Theme.Text
            keyBtn.AutoButtonColor = false
            corner(keyBtn, 5)

            local tglBtn = Instance.new("TextButton", holder)
            tglBtn.Size = UDim2.new(0, 44, 0, 22)
            tglBtn.Position = UDim2.new(1, -48, 0.5, -11)
            tglBtn.Font = Theme.FontBold
            tglBtn.TextSize = 10
            tglBtn.TextColor3 = Theme.Text
            tglBtn.AutoButtonColor = false
            corner(tglBtn, 5)

            local state = cfg.Default and true or false
            local boundKey = cfg.Keybind

            local function updateVisuals()
                tglBtn.Text = state and "ON" or "OFF"
                tglBtn.BackgroundColor3 = state and Theme.Success or Theme.Surface2
            end
            local function updateKeyVisual()
                keyBtn.Text = boundKey or UI.tr("key_label")
                keyBtn.BackgroundColor3 = boundKey and Theme.Primary or Theme.Surface2
                keyBtn.TextColor3 = boundKey and Theme.Text or Theme.TextDim
            end

            local handle = {
                id = cfg.FeatureId,
                keyBtn = keyBtn,
                toggleBtn = tglBtn,
                GetState = function() return state end,
                SetState = function(v, silent)
                    state = v and true or false
                    updateVisuals()
                    if not silent and cfg.Callback then pcall(cfg.Callback, state) end
                end,
                Toggle = function()
                    state = not state
                    updateVisuals()
                    if cfg.Callback then pcall(cfg.Callback, state) end
                end,
                setKeybind = function(key) boundKey = key; updateKeyVisual() end,
                Sync = updateVisuals,
            }

            updateVisuals()
            updateKeyVisual()
            UI:registerUpdater(function()
                if cfg.NameKey then
                    titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. UI.tr(cfg.NameKey)
                else
                    titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or "Toggle")
                end
                updateKeyVisual()
            end)
            if cfg.NameKey then
                titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. UI.tr(cfg.NameKey)
            else
                titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or "Toggle")
            end

            tglBtn.MouseButton1Click:Connect(function() handle.Toggle() end)
            keyBtn.MouseButton1Click:Connect(function()
                if cfg.OnKeybindClick then cfg.OnKeybindClick(cfg.FeatureId, handle) end
            end)

            if cfg.FeatureId then
                self.window.handles[cfg.FeatureId] = handle
                self.window.featureSetters[cfg.FeatureId] = function(v) handle.SetState(v, true) end
            end
            return handle
        end

        function tab:CreateSlider(cfg)
            cfg = cfg or {}
            local minV, maxV = cfg.Min or 0, cfg.Max or 100
            local cur = cfg.Default or minV
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -10, 0, 46)
            holder.BackgroundColor3 = Theme.Surface
            holder.BorderSizePixel = 0
            corner(holder, 6)

            local titleLbl = Instance.new("TextLabel", holder)
            titleLbl.Size = UDim2.new(0.7, 0, 0, 18)
            titleLbl.Position = UDim2.new(0, 10, 0, 4)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Font = Theme.Font
            titleLbl.TextSize = 12
            titleLbl.TextColor3 = Theme.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left

            local valLbl = Instance.new("TextLabel", holder)
            valLbl.Size = UDim2.new(0.25, 0, 0, 18)
            valLbl.Position = UDim2.new(0.72, 0, 0, 4)
            valLbl.BackgroundTransparency = 1
            valLbl.Font = Theme.FontBold
            valLbl.TextSize = 11
            valLbl.TextColor3 = Theme.Primary
            valLbl.Text = tostring(cur)
            valLbl.TextXAlignment = Enum.TextXAlignment.Right

            local barBg = Instance.new("Frame", holder)
            barBg.Size = UDim2.new(1, -20, 0, 5)
            barBg.Position = UDim2.new(0, 10, 0, 30)
            barBg.BackgroundColor3 = Theme.Surface2
            barBg.BorderSizePixel = 0
            corner(barBg, 999)

            local fill = Instance.new("Frame", barBg)
            fill.Size = UDim2.new((cur - minV) / (maxV - minV), 0, 1, 0)
            fill.BackgroundColor3 = Theme.Primary
            fill.BorderSizePixel = 0
            corner(fill, 999)

            local click = Instance.new("TextButton", holder)
            click.Size = UDim2.new(1, 0, 1, 0)
            click.BackgroundTransparency = 1
            click.Text = ""

            local function setVisual(v)
                cur = v
                valLbl.Text = tostring(cur)
                fill.Size = UDim2.new((cur - minV) / (maxV - minV), 0, 1, 0)
            end

            local dragging = false
            local function update(x)
                local p, s = barBg.AbsolutePosition, barBg.AbsoluteSize
                if s.X <= 0 then return end
                local raw = (x - p.X) / s.X
                if raw < 0 then raw = 0 end
                if raw > 1 then raw = 1 end
                local v = math.floor(minV + (maxV - minV) * raw)
                setVisual(v)
                if cfg.Callback then pcall(cfg.Callback, v) end
            end

            click.MouseButton1Down:Connect(function()
                dragging = true
                update(UserInputService:GetMouseLocation().X)
            end)

            table.insert(self.window.connections, UserInputService.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end))

            table.insert(self.window.connections, RunService.RenderStepped:Connect(function()
                if dragging then update(UserInputService:GetMouseLocation().X) end
            end))

            local handle = {
                id = cfg.FeatureId,
                SetValue = function(v, silent)
                    setVisual(v)
                    if not silent and cfg.Callback then pcall(cfg.Callback, v) end
                end,
                Sync = function() setVisual(cur) end,
            }

            UI:registerUpdater(function()
                if cfg.NameKey then
                    titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. UI.tr(cfg.NameKey)
                else
                    titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or "Slider")
                end
            end)
            if cfg.NameKey then
                titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. UI.tr(cfg.NameKey)
            else
                titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or "Slider")
            end

            if cfg.FeatureId then
                self.window.handles[cfg.FeatureId] = handle
                self.window.featureSetters[cfg.FeatureId] = function(v) handle.SetValue(v, true) end
            end
            return handle
        end

        function tab:CreateButton(cfg)
            cfg = cfg or {}
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -10, 0, 34)
            holder.BackgroundColor3 = cfg.Danger and Color3.fromRGB(60, 25, 25) or Theme.Surface
            holder.BorderSizePixel = 0
            corner(holder, 6)

            local btn = Instance.new("TextButton", holder)
            btn.Size = UDim2.new(1, 0, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Font = Theme.Font
            btn.TextColor3 = cfg.Danger and Theme.Danger or Theme.Text
            btn.TextSize = 12
            btn.AutoButtonColor = false

            local function refreshText()
                if cfg.GetText then
                    btn.Text = cfg.GetText()
                elseif cfg.NameKey then
                    btn.Text = UI.tr(cfg.NameKey)
                else
                    btn.Text = cfg.Name or "Button"
                end
            end

            refreshText()
            UI:registerUpdater(refreshText)

            btn.MouseEnter:Connect(function()
                holder.BackgroundColor3 = cfg.Danger and Color3.fromRGB(80, 30, 30) or Theme.Primary
            end)
            btn.MouseLeave:Connect(function()
                holder.BackgroundColor3 = cfg.Danger and Color3.fromRGB(60, 25, 25) or Theme.Surface
            end)
            btn.MouseButton1Click:Connect(function()
                if cfg.Callback then pcall(cfg.Callback) end
                refreshText()
            end)
            return btn
        end

        return tab
    end

    return Window
end

getgenv().BetaX_Embedded_UI = UI
_G.BetaX_Embedded_UI = UI
return UI