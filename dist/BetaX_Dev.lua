-- BetaX DEV BUNDLE v1.1.1 (File-Aware Error Reporting)
local _UI_SRC = [====[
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
]====]
local _GAME_SRC = [====[
-- ============================================================
-- arsenal.lua
-- ============================================================

local Arsenal = {}

function Arsenal.Init(ctx)
    local UI = ctx.UI
    local gameName = ctx.gameName or "arsenal"
    local GAME_VERSION = "1.1"
    local FULL_VERSION = "BetaX V" .. GAME_VERSION .. " - " .. gameName
    local SHORT_VERSION = "V" .. GAME_VERSION .. " - " .. gameName

    print("[BetaX] Initializing " .. FULL_VERSION .. "...")

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local VirtualInput = game:GetService("VirtualInputManager")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local HttpService = game:GetService("HttpService")
    local Lighting = game:GetService("Lighting")
    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local UNLOADED = false
    local tr = function(k, ...) return UI.tr(k, ...) end

    local function isEnemy(player)
        if player == LocalPlayer then return false end
        if not player.Character then return false end
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return false end
        local myTeam = LocalPlayer.Team
        if myTeam == nil then return true end
        if player.Team == nil then return false end
        return player.Team ~= myTeam
    end

    local State = {
        silentHeadshot = false, silentFov = 120,
        aimbot = false, aimbotMode = "Legit", aimbotFov = 120,
        wallCheck = false,
        headExpander = false, headExpanderSize = 3,
        backstab = false,
        triggerbot = false, triggerDelay = 30,
        noRecoil = false, rapidFire = false, fastReload = false, instaReload = false,
        autoShoot = false, autoShootFov = 100,
        speed = false, speedValue = 50,
        airJump = false,
        antiAfk = false,
        esp = false, espBox = true, espName = true, espDistance = true,
        espHealth = true, espTracer = false, espHeadDot = true,
        espMaxDistance = 500,
        lowGraphics = false, noShadows = false, noFog = false, noParticles = false,
        language = "en",
        callbacks = {},
        keybinds = {
            silentHeadshot = "X", backstab = "E",
            aimbot = nil, headExpander = nil, triggerbot = nil,
            noRecoil = nil, rapidFire = nil, fastReload = nil, instaReload = nil,
            autoShoot = nil, speed = nil, airJump = nil, antiAfk = nil, esp = nil,
        },
    }

    local FeatureNameKeys = {
        silentHeadshot = "feat_silent_headshot",
        aimbot = "feat_aimbot",
        headExpander = "feat_head_expander",
        backstab = "feat_backstab",
        triggerbot = "feat_triggerbot",
        noRecoil = "feat_no_recoil",
        rapidFire = "feat_rapid_fire",
        fastReload = "feat_fast_reload",
        instaReload = "feat_insta_reload",
        autoShoot = "feat_auto_shoot",
        speed = "feat_speed",
        airJump = "feat_infinite_jump",
        antiAfk = "feat_anti_afk",
        esp = "feat_player_esp",
    }

    local function getBasePart(parent, ...)
        if not parent then return nil end
        for _, name in ipairs({ ... }) do
            for _, child in ipairs(parent:GetChildren()) do
                if child.Name == name and child:IsA("BasePart") then return child end
            end
        end
        return nil
    end

    local function hasLineOfSight(fromPos, targetPart)
        if not targetPart or not targetPart.Parent then return false end
        if not targetPart:IsA("BasePart") then return false end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        local exclusions = {}
        if LocalPlayer.Character then table.insert(exclusions, LocalPlayer.Character) end
        table.insert(exclusions, targetPart.Parent)
        params.FilterDescendantsInstances = exclusions
        local direction = targetPart.Position - fromPos
        local distance = direction.Magnitude
        if distance < 0.1 then return true end
        local unitDir = direction.Unit
        local origin = fromPos + unitDir * 2
        local rayLength = distance - 2
        if rayLength <= 0 then return true end
        return workspace:Raycast(origin, unitDir * rayLength, params) == nil
    end

    local Window = UI:CreateWindow({ ToggleKey = Enum.KeyCode.K })
    Window:setSubtitle(SHORT_VERSION)

    -- ========================================================
    -- KEYBIND MANAGER
    -- ========================================================

    local Keybind = { recordingFor = nil, handle = nil }

    function Keybind.startRecording(featKey, handle)
        if Keybind.recordingFor then return end
        Keybind.recordingFor = featKey
        Keybind.handle = handle
        if handle and handle.keyBtn then
            handle.keyBtn.Text = "..."
            handle.keyBtn.BackgroundColor3 = UI.Theme.Warning
        end
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if UNLOADED or gp then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        if Keybind.recordingFor then
            local featKey = Keybind.recordingFor
            local handle = Keybind.handle
            local function restore()
                Keybind.recordingFor = nil
                Keybind.handle = nil
                if handle then handle.setKeybind(State.keybinds[featKey]) end
            end
            if input.KeyCode == Enum.KeyCode.Escape then
                restore()
                return
            end
            local newKey = input.KeyCode.Name
            if newKey == "K" then
                Window:Notify(tr("notify_keybind_blocked"), tr("notify_k_reserved"), 4, "error")
                restore()
                return
            end
            for otherId, otherKey in pairs(State.keybinds) do
                if otherKey == newKey and otherId ~= featKey then
                    local lbl = tr(FeatureNameKeys[otherId] or otherId)
                    Window:Notify(tr("notify_keybind_in_use"), string.format(tr("msg_key_in_use"), newKey, lbl), 4, "error")
                    restore()
                    return
                end
            end
            State.keybinds[featKey] = newKey
            Keybind.recordingFor = nil
            Keybind.handle = nil
            if handle then handle.setKeybind(newKey) end
            return
        end

        local keyName = input.KeyCode.Name
        for featKey, bound in pairs(State.keybinds) do
            if bound and bound == keyName then
                if featKey == "backstab" then
                    if State.backstab then
                        local fn = State.callbacks["doBackstabAction"]
                        if fn then fn() end
                    end
                else
                    local h = Window.handles[featKey]
                    if h and h.Toggle then
                        h.Toggle()
                    else
                        State[featKey] = not State[featKey]
                        local cb = State.callbacks[featKey]
                        if cb then pcall(cb, State[featKey]) end
                        if h and h.SetState then h.SetState(State[featKey], true) end
                    end
                end
            end
        end
    end)

    -- ========================================================
    -- FOV CIRCLE
    -- ========================================================

    local fovCircle = nil
    if Drawing and Drawing.new then
        local ok, c = pcall(function()
            local d = Drawing.new("Circle")
            d.Color = Color3.fromRGB(255, 30, 40)
            d.Thickness = 1.5
            d.Filled = false
            d.NumSides = 100
            d.Transparency = 1
            d.Radius = 25
            d.Visible = false
            return d
        end)
        if ok then fovCircle = c end
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not fovCircle then return end
        local mouse = UserInputService:GetMouseLocation()
        fovCircle.Position = Vector2.new(mouse.X, mouse.Y)
        if State.silentHeadshot then
            fovCircle.Visible = true
            fovCircle.Radius = State.silentFov / 6
        elseif State.autoShoot then
            fovCircle.Visible = true
            fovCircle.Radius = State.autoShootFov / 6
        elseif State.aimbot then
            fovCircle.Visible = true
            fovCircle.Radius = (State.aimbotMode == "Normal") and (State.aimbotFov / 6) or 25
        else
            fovCircle.Visible = false
        end
    end)

    -- ========================================================
    -- AIMBOT + WALL CHECK
    -- ========================================================

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not State.aimbot then return end
        local mouse = UserInputService:GetMouseLocation()
        local minDist = (State.aimbotMode == "Normal") and (State.aimbotFov or 120) or 25
        local closest, best = nil, minDist
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < best then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                best = d
                                closest = head
                            end
                        end
                    end
                end
            end
        end
        if closest then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position)
        end
    end)

    -- ========================================================
    -- SILENT HEADSHOT
    -- ========================================================

    local silentHolding, silentTarget, silentOriginalCam = false, nil, nil

    local function getClosestHeadInFov()
        local mouse = UserInputService:GetMouseLocation()
        local closest, minDist = nil, State.silentFov
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < minDist then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                minDist = d
                                closest = p
                            end
                        end
                    end
                end
            end
        end
        return closest
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not silentHolding then return end
        if not silentTarget or not silentTarget.Character then silentHolding = false; return end
        local head = silentTarget.Character:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then silentHolding = false; return end
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if UNLOADED or gp or not State.silentHeadshot then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        silentOriginalCam = Camera.CFrame
        local target = getClosestHeadInFov()
        if not target or not target.Character then return end
        silentTarget = target
        silentHolding = true
        local head = target.Character:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
        end
    end)

    UserInputService.InputEnded:Connect(function(input, gp)
        if UNLOADED or gp then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        if silentHolding then
            silentHolding = false
            silentTarget = nil
            if silentOriginalCam then
                Camera.CFrame = silentOriginalCam
                silentOriginalCam = nil
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        silentHolding = false
        silentTarget = nil
        silentOriginalCam = nil
    end)

    -- ========================================================
    -- TRIGGERBOT
    -- ========================================================

    local lastTrigger = 0

    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.triggerbot then return end
        local now = tick()
        local delaySec = (State.triggerDelay or 30) / 1000
        if now - lastTrigger < delaySec then return end
        local mouse = UserInputService:GetMouseLocation()
        local hit = false
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d <= 15 then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                hit = true
                                break
                            end
                        end
                    end
                end
            end
        end
        if hit then
            lastTrigger = now
            pcall(function()
                VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            pcall(function() mouse1click() end)
        end
    end)

    -- ========================================================
    -- AUTO SHOOT
    -- ========================================================

    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.autoShoot then return end
        local mouse = UserInputService:GetMouseLocation()
        local targetInFov = false
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < State.autoShootFov then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                targetInFov = true
                                break
                            end
                        end
                    end
                end
            end
        end
        if targetInFov then
            pcall(function()
                VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.01)
                VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            pcall(function() mouse1click() end)
        end
    end)

    -- ========================================================
    -- HEAD EXPANDER
    -- ========================================================

    local hitboxSaved = {}

    local function saveOriginal(player, part)
        if not player or not part or not part:IsA("BasePart") then return end
        if not hitboxSaved[player] then hitboxSaved[player] = {} end
        if not hitboxSaved[player][part] then
            local ok, sz = pcall(function() return part.Size end)
            if ok and sz then hitboxSaved[player][part] = sz end
        end
    end

    local function restorePlayer(player)
        local saved = hitboxSaved[player]
        if not saved then return end
        for part, size in pairs(saved) do
            if part and part.Parent and part:IsA("BasePart") then
                pcall(function() part.Size = size end)
            end
        end
        hitboxSaved[player] = nil
    end

    local function restoreAll()
        for player in pairs(hitboxSaved) do restorePlayer(player) end
        hitboxSaved = {}
    end

    local function expandPlayer(p, size)
        if not p.Character then return end
        local head = getBasePart(p.Character, "Head")
        if head then
            saveOriginal(p, head)
            local base = hitboxSaved[p] and hitboxSaved[p][head]
            if base then
                pcall(function()
                    head.Size = Vector3.new(base.X * size, base.Y * math.min(size, 4), base.Z * size)
                    head.Transparency = 0.7
                    head.CanCollide = false
                    head.Massless = true
                end)
            end
        end
        local headHB = getBasePart(p.Character, "HeadHB")
        if headHB then
            saveOriginal(p, headHB)
            local base = hitboxSaved[p] and hitboxSaved[p][headHB]
            if base then
                local hbMult = math.min(size * 1.5, 12)
                pcall(function()
                    headHB.Size = Vector3.new(base.X * hbMult, base.Y * hbMult, base.Z * hbMult)
                    headHB.Transparency = 1
                    headHB.CanCollide = false
                    headHB.Massless = true
                end)
            end
        end
        local torso = getBasePart(p.Character, "Torso", "UpperTorso")
        if torso then
            saveOriginal(p, torso)
            local base = hitboxSaved[p] and hitboxSaved[p][torso]
            if base then
                local tMult = math.min(size * 0.7, 3)
                pcall(function()
                    torso.Size = Vector3.new(base.X * tMult, base.Y * tMult, base.Z * tMult)
                    torso.Transparency = 0.7
                    torso.CanCollide = false
                    torso.Massless = true
                end)
            end
        end
    end

    local heTick = 0
    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.headExpander then return end
        heTick = heTick + 1
        if heTick % 3 ~= 0 then return end
        pcall(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p == LocalPlayer then
                elseif isEnemy(p) then
                    if p.Character then expandPlayer(p, State.headExpanderSize) end
                elseif hitboxSaved[p] then
                    restorePlayer(p)
                end
            end
        end)
    end)

    -- ========================================================
    -- BACKSTAB
    -- ========================================================

    local backstabLock = { active = false, target = nil, endTime = 0 }

    local function getClosestEnemyAnywhere()
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myHRP then return nil end
        local closest, closestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and hrp:IsA("BasePart") then
                    local d = (hrp.Position - myHRP.Position).Magnitude
                    if d and d < closestDist then
                        closestDist = d
                        closest = p
                    end
                end
            end
        end
        return closest
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not backstabLock.active then return end
        if tick() >= backstabLock.endTime then
            backstabLock.active = false
            backstabLock.target = nil
            return
        end
        local target = backstabLock.target
        if target and target.Character then
            local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
            local mHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if tHRP and mHRP and tHRP:IsA("BasePart") and mHRP:IsA("BasePart") then
                Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
            end
        end
    end)

    local function doBackstab()
        if UNLOADED then return end
        local target = getClosestEnemyAnywhere()
        if not target or not target.Character then return end
        local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
        local mHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not tHRP or not mHRP then return end
        if not tHRP:IsA("BasePart") or not mHRP:IsA("BasePart") then return end
        mHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 2)
        backstabLock.active = true
        backstabLock.target = target
        backstabLock.endTime = tick() + 0.5
        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
        task.wait(0.08)
        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
        task.wait(0.02)
        for _ = 1, 3 do
            pcall(function()
                VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.02)
                VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            pcall(function() mouse1click() end)
            task.wait(0.05)
        end
    end
    State.callbacks["doBackstabAction"] = doBackstab

    -- ========================================================
    -- WEAPON MODS
    -- ========================================================

    local reloadOriginals = {}

    RunService.Heartbeat:Connect(function()
        if UNLOADED then return end
        if not (State.rapidFire or State.noRecoil or State.fastReload or State.instaReload) then return end
        local char = LocalPlayer.Character
        if not char then return end
        local containers = { char }
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then table.insert(containers, backpack) end
        for _, container in ipairs(containers) do
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    if State.rapidFire then
                        pcall(function()
                            for _, name in ipairs({ "FireRate", "BFireRate", "RateOfFire" }) do
                                local f = tool:FindFirstChild(name)
                                if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                                    f.Value = 0.03
                                elseif typeof(tool[name]) == "number" then
                                    tool[name] = 0.03
                                end
                            end
                            for _, name in ipairs({ "Cooldown", "EquipTime", "EquipCooldown", "SwapCooldown", "NextFire" }) do
                                local f = tool:FindFirstChild(name)
                                if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                                    f.Value = 0
                                elseif typeof(tool[name]) == "number" then
                                    tool[name] = 0
                                end
                            end
                        end)
                    end
                    if State.noRecoil then
                        pcall(function()
                            for _, d in ipairs(tool:GetDescendants()) do
                                if d:IsA("NumberValue") or d:IsA("IntValue") then
                                    local n = d.Name:lower()
                                    if n:find("recoil") or n:find("kick") or n:find("spread") then
                                        d.Value = 0
                                    end
                                end
                            end
                        end)
                    end
                    if State.fastReload and not State.instaReload then
                        pcall(function()
                            for _, d in ipairs(tool:GetDescendants()) do
                                if d:IsA("NumberValue") or d:IsA("IntValue") then
                                    if d.Name:lower():find("reload") then
                                        if not reloadOriginals[d] then
                                            reloadOriginals[d] = d.Value
                                        end
                                        d.Value = reloadOriginals[d] * 0.3
                                    end
                                end
                            end
                        end)
                    end
                    if State.instaReload then
                        pcall(function()
                            for _, d in ipairs(tool:GetDescendants()) do
                                if d:IsA("NumberValue") or d:IsA("IntValue") then
                                    if d.Name:lower():find("reload") then
                                        d.Value = 0
                                    end
                                end
                            end
                        end)
                    end
                end
            end
        end
    end)

    coroutine.wrap(function()
        while true do
            if UNLOADED then return end
            if State.rapidFire or State.noRecoil or State.fastReload or State.instaReload then
                pcall(function()
                    if ReplicatedStorage:FindFirstChild("Weapons") then
                        for _, d in ipairs(ReplicatedStorage.Weapons:GetDescendants()) do
                            if d:IsA("NumberValue") or d:IsA("IntValue") then
                                local n = d.Name:lower()
                                if State.rapidFire and (n == "firerate" or n == "bfirerate" or n == "rateoffire") then
                                    d.Value = 0.03
                                elseif State.rapidFire and (n:find("cooldown") or n:find("equip") or n:find("swap")) then
                                    d.Value = 0
                                elseif State.noRecoil and (n == "recoilcontrol" or n:find("recoil")) then
                                    d.Value = 0
                                elseif State.fastReload and not State.instaReload and n:find("reload") then
                                    if not reloadOriginals[d] then reloadOriginals[d] = d.Value end
                                    d.Value = reloadOriginals[d] * 0.3
                                elseif State.instaReload and n:find("reload") then
                                    d.Value = 0
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(1)
        end
    end)()

    -- ========================================================
    -- SPEED, JUMP, ANTI-AFK
    -- ========================================================

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not State.speed then return end
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= State.speedValue then
                hum.WalkSpeed = State.speedValue
            end
        end
    end)

    local airJumpConn = nil
    local function startAirJump()
        if airJumpConn then airJumpConn:Disconnect() end
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hum = char:WaitForChild("Humanoid")
        hum.JumpPower = 70
        airJumpConn = UserInputService.JumpRequest:Connect(function()
            if UNLOADED or not State.airJump then return end
            if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end

    local function stopAirJump()
        if airJumpConn then airJumpConn:Disconnect(); airJumpConn = nil end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 50 end
    end

    LocalPlayer.Idled:Connect(function()
        if UNLOADED or not State.antiAfk then return end
        pcall(function()
            VirtualInput:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
            task.wait(0.1)
            VirtualInput:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
        end)
    end)

    -- ========================================================
    -- ESP MODULAR
    -- ========================================================

    local ESP = { data = {} }

    local function createESP(p)
        if ESP.data[p] or not p.Character then return end
        local chams = Instance.new("Highlight")
        chams.Adornee = p.Character
        chams.FillColor = Color3.fromRGB(255, 30, 40)
        chams.FillTransparency = 0.6
        chams.OutlineColor = Color3.fromRGB(255, 255, 255)
        chams.OutlineTransparency = 0.3
        chams.Parent = p.Character

        local function newDrawing(class, props)
            if not Drawing or not Drawing.new then return nil end
            local ok, d = pcall(function()
                local dr = Drawing.new(class)
                for k, v in pairs(props) do dr[k] = v end
                dr.Visible = false
                return dr
            end)
            return ok and d or nil
        end
        ESP.data[p] = {
            chams = chams,
            box = newDrawing("Square", { Thickness = 1.5, Color = Color3.fromRGB(255, 30, 40), Filled = false, Transparency = 1 }),
            name = newDrawing("Text", { Size = 14, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255) }),
            distance = newDrawing("Text", { Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 80, 80) }),
            health = newDrawing("Line", { Thickness = 3, Color = Color3.fromRGB(0, 255, 0) }),
            tracer = newDrawing("Line", { Thickness = 1.2, Color = Color3.fromRGB(255, 30, 40) }),
            headDot = newDrawing("Circle", { Radius = 4, NumSides = 20, Thickness = 1, Filled = false, Color = Color3.fromRGB(255, 255, 255) }),
        }
    end

    local function removeESP(p)
        local d = ESP.data[p]
        if not d then return end
        if d.chams then d.chams:Destroy() end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            if d[key] and d[key].Remove then pcall(function() d[key]:Remove() end) end
        end
        ESP.data[p] = nil
    end

    local function clearAllESP()
        for p in pairs(ESP.data) do removeESP(p) end
        ESP.data = {}
    end

    local function hideAll(p)
        local d = ESP.data[p]
        if not d then return end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            if d[key] then d[key].Visible = false end
        end
        if d.chams then d.chams.Enabled = false end
    end

    local function updateESP(p, char)
        local d = ESP.data[p]
        if not d then return end
        if not State.esp or not isEnemy(p) then hideAll(p); return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not head or not hrp then hideAll(p); return end
        if not head:IsA("BasePart") or not hrp:IsA("BasePart") then hideAll(p); return end

        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myHRP then return end
        local dist = math.floor((head.Position - myHRP.Position).Magnitude)
        if dist > State.espMaxDistance then hideAll(p); return end

        if d.chams then d.chams.Enabled = true end

        local headSp, headOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local hrpSp, hrpOn = Camera:WorldToViewportPoint(hrp.Position)
        local footSp, footOn = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

        if d.box then
            if State.espBox and headOn and footOn then
                local h = math.abs(footSp.Y - headSp.Y)
                local w = h * 0.6
                local cx = (headSp.X + footSp.X) / 2
                local cy = (headSp.Y + footSp.Y) / 2
                d.box.Position = Vector2.new(cx - w / 2, cy - h / 2)
                d.box.Size = Vector2.new(w, h)
                d.box.Visible = true
            else
                d.box.Visible = false
            end
        end

        if d.name then
            if State.espName and headOn then
                d.name.Position = Vector2.new(headSp.X, headSp.Y - 20)
                d.name.Text = p.Name
                d.name.Visible = true
            else
                d.name.Visible = false
            end
        end

        if d.distance then
            if State.espDistance and headOn then
                d.distance.Position = Vector2.new(headSp.X, headSp.Y - 6)
                d.distance.Text = dist .. "m"
                d.distance.Visible = true
            else
                d.distance.Visible = false
            end
        end

        if d.health then
            if State.espHealth and headOn and footOn then
                local h = math.abs(footSp.Y - headSp.Y)
                local maxHP = hum.MaxHealth
                local hr = 1
                if maxHP and maxHP > 0 then
                    hr = math.max(0, math.min(1, hum.Health / maxHP))
                end
                local bx = headSp.X + (h * 0.6) / 2 + 5
                local by = headSp.Y + h
                local fy = by - (h * hr)
                d.health.From = Vector2.new(bx, fy)
                d.health.To = Vector2.new(bx, by)
                if hr > 0.6 then
                    d.health.Color = Color3.fromRGB(0, 255, 0)
                elseif hr > 0.3 then
                    d.health.Color = Color3.fromRGB(255, 200, 0)
                else
                    d.health.Color = Color3.fromRGB(255, 40, 40)
                end
                d.health.Visible = true
            else
                d.health.Visible = false
            end
        end

        if d.tracer then
            if State.espTracer and hrpOn then
                d.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                d.tracer.To = Vector2.new(hrpSp.X, hrpSp.Y)
                d.tracer.Visible = true
            else
                d.tracer.Visible = false
            end
        end

        if d.headDot then
            if State.espHeadDot and headOn then
                d.headDot.Position = Vector2.new(headSp.X, headSp.Y)
                d.headDot.Visible = true
            else
                d.headDot.Visible = false
            end
        end
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not State.esp then return end
        pcall(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    if not ESP.data[p] then createESP(p) end
                    updateESP(p, p.Character)
                end
            end
        end)
    end)
    Players.PlayerRemoving:Connect(function(p) removeESP(p) end)

    -- ========================================================
    -- OPTIMIZATIONS
    -- ========================================================

    local optBackup = {
        fogEnd = Lighting.FogEnd,
        fogStart = Lighting.FogStart,
        globalShadows = Lighting.GlobalShadows,
        qualityLevel = nil,
        atmosphereData = {},
        particles = {},
    }
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("Atmosphere") then
            table.insert(optBackup.atmosphereData, { obj = c, D = c.Density, H = c.Haze, G = c.Glare })
        end
    end
    pcall(function() optBackup.qualityLevel = settings().Rendering.QualityLevel end)

    local function applyLowGraphics(v)
        if v then
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        elseif optBackup.qualityLevel then
            pcall(function() settings().Rendering.QualityLevel = optBackup.qualityLevel end)
        end
    end

    local function applyNoShadows(v)
        pcall(function() Lighting.GlobalShadows = not v end)
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                pcall(function() d.CastShadow = not v end)
            end
        end
    end

    local function applyNoFog(v)
        if v then
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
            for _, c in ipairs(Lighting:GetChildren()) do
                if c:IsA("Atmosphere") then
                    c.Density = 0
                    c.Haze = 0
                    c.Glare = 0
                end
            end
        else
            Lighting.FogEnd = optBackup.fogEnd
            Lighting.FogStart = optBackup.fogStart
            for _, data in ipairs(optBackup.atmosphereData) do
                if data.obj and data.obj.Parent then
                    pcall(function()
                        data.obj.Density = data.D
                        data.obj.Haze = data.H
                        data.obj.Glare = data.G
                    end)
                end
            end
        end
    end

    local function applyNoParticles(v)
        if v then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Trail") then
                    if optBackup.particles[d] == nil then optBackup.particles[d] = d.Enabled end
                    pcall(function() d.Enabled = false end)
                end
            end
        else
            for obj, orig in pairs(optBackup.particles) do
                if obj and obj.Parent then
                    pcall(function() obj.Enabled = orig end)
                end
            end
            optBackup.particles = {}
        end
    end

    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.noParticles then return end
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
                pcall(function() d.Enabled = false end)
            end
        end
    end)

    -- ========================================================
    -- CONFIG SYSTEM
    -- ========================================================

    local BASE_FOLDER = "BetaX_Configs"
    local CONFIG_FOLDER = BASE_FOLDER .. "/Arsenal"
    local AUTOLOAD_FILE = "BetaX_Arsenal_Autoload.txt"

    local function ensureFolder()
        if makefolder then
            if not isfolder(BASE_FOLDER) then pcall(function() makefolder(BASE_FOLDER) end) end
            if not isfolder(CONFIG_FOLDER) then pcall(function() makefolder(CONFIG_FOLDER) end) end
        end
    end

    local function getConfigPath(name) return CONFIG_FOLDER .. "/" .. name .. ".json" end
    local function getAutoloadPath() return AUTOLOAD_FILE end

    local function saveConfigNamed(name)
        ensureFolder()
        local data = { version = GAME_VERSION, state = {}, keybinds = State.keybinds }
        for k, v in pairs(State) do
            if k ~= "keybinds" and k ~= "callbacks" and type(v) ~= "function" and type(v) ~= "table" then
                data.state[k] = v
            end
        end
        local json = HttpService:JSONEncode(data)
        local ok = pcall(function() writefile(getConfigPath(name), json) end)
        if ok then
            Window:Notify(tr("notify_saved", name), "", 3, "success")
            return true
        else
            Window:Notify(tr("notify_error"), tr("notify_failed_save"), 4, "error")
            return false
        end
    end

    local function applyStateToUIAndCallbacks()
        if UI.setLanguage and State.language then UI:setLanguage(State.language) end
        for id, setter in pairs(Window.featureSetters) do
            local v = State[id]
            if v ~= nil then pcall(setter, v) end
        end
        for id, h in pairs(Window.handles) do
            if h.setKeybind then pcall(h.setKeybind, State.keybinds[id]) end
        end
        if State.headExpander then
            for _, p in ipairs(Players:GetPlayers()) do
                if isEnemy(p) and p.Character then
                    expandPlayer(p, State.headExpanderSize)
                end
            end
        else
            restoreAll()
        end
        if State.esp then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and not ESP.data[p] then
                    createESP(p)
                end
            end
        else
            clearAllESP()
        end
        if State.airJump then startAirJump() else stopAirJump() end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if State.speed then
                hum.WalkSpeed = State.speedValue
            else
                hum.WalkSpeed = 16
            end
        end
        if not State.fastReload and not State.instaReload then
            for value, original in pairs(reloadOriginals) do
                pcall(function() value.Value = original end)
            end
            reloadOriginals = {}
        end
        applyLowGraphics(State.lowGraphics)
        applyNoShadows(State.noShadows)
        applyNoFog(State.noFog)
        applyNoParticles(State.noParticles)
        for id, cb in pairs(State.callbacks) do
            if id ~= "doBackstabAction" then pcall(cb, State[id]) end
        end
    end

    local function loadConfigNamed(name)
        local ok, content = pcall(function() return readfile(getConfigPath(name)) end)
        if not ok or not content then
            Window:Notify(tr("notify_error"), tr("notify_not_found"), 4, "error")
            return false
        end
        local success, data = pcall(function() return HttpService:JSONDecode(content) end)
        if not success or not data then
            Window:Notify(tr("notify_error"), tr("notify_corrupted"), 4, "error")
            return false
        end
        if data.state then
            for k, v in pairs(data.state) do
                if type(v) ~= "table" and type(v) ~= "function" then
                    State[k] = v
                end
            end
        end
        if data.keybinds then
            for k, v in pairs(data.keybinds) do State.keybinds[k] = v end
        end
        applyStateToUIAndCallbacks()
        Window:Notify(tr("notify_loaded", name), "", 3, "info")
        return true
    end

    local function deleteConfigNamed(name)
        local path = getConfigPath(name)
        if isfile and isfile(path) then
            pcall(function() delfile(path) end)
            Window:Notify(tr("notify_deleted", name), "", 3, "info")
            return true
        end
        return false
    end

    local function listConfigs()
        local list = {}
        if listfiles and isfolder and isfolder(CONFIG_FOLDER) then
            for _, file in ipairs(listfiles(CONFIG_FOLDER)) do
                if file:sub(-5) == ".json" then
                    local name = file:match("([^/\\]+)%.json$")
                    if name then table.insert(list, name) end
                end
            end
        end
        return list
    end

    local function setAutoload(name)
        ensureFolder()
        local ok = pcall(function() writefile(getAutoloadPath(), name) end)
        if ok then Window:Notify(tr("notify_autoload_set", name), "", 3, "success") end
    end

    local function clearAutoload()
        pcall(function()
            if isfile and isfile(getAutoloadPath()) then delfile(getAutoloadPath()) end
        end)
        Window:Notify(tr("notify_autoload_off"), "", 3, "info")
    end

    local function getAutoload()
        local ok, content = pcall(function() return readfile(getAutoloadPath()) end)
        if ok and content and content ~= "" then return content end
        return nil
    end

    -- ========================================================
    -- TABS
    -- ========================================================

    local function hookKeybind(cfg)
        cfg.OnKeybindClick = function(featKey, handle)
            Keybind.startRecording(featKey, handle)
        end
        return cfg
    end

    local CombatTab = Window:CreateTab("tab_combat", "⚔️")
    CombatTab:CreateSection("sec_aim")

    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_silent_headshot",
        Icon = "🎯",
        FeatureId = "silentHeadshot",
        Keybind = State.keybinds.silentHeadshot,
        Default = State.silentHeadshot,
        Callback = function(v) State.silentHeadshot = v end,
    }))

    CombatTab:CreateSlider({
        NameKey = "feat_silent_fov",
        Icon = "📐",
        FeatureId = "silentFov",
        Min = 30,
        Max = 300,
        Default = State.silentFov,
        Callback = function(v) State.silentFov = v end,
    })

    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_aimbot",
        Icon = "🤖",
        FeatureId = "aimbot",
        Keybind = State.keybinds.aimbot,
        Default = State.aimbot,
        Callback = function(v) State.aimbot = v end,
    }))

    local function updateAimbotModeButton()
        local modeKey = (State.aimbotMode == "Normal") and "mode_normal" or "mode_legit"
        return tr("feat_aimbot_mode") .. ": " .. tr(modeKey)
    end

    CombatTab:CreateButton({
        GetText = updateAimbotModeButton,
        Callback = function()
            State.aimbotMode = (State.aimbotMode == "Legit") and "Normal" or "Legit"
        end,
    })

    CombatTab:CreateSlider({
        NameKey = "feat_aimbot_fov",
        Icon = "📐",
        FeatureId = "aimbotFov",
        Min = 30,
        Max = 300,
        Default = State.aimbotFov,
        Callback = function(v) State.aimbotFov = v end,
    })

    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_wall_check",
        Icon = "🧱",
        FeatureId = "wallCheck",
        Default = State.wallCheck,
        Callback = function(v) State.wallCheck = v end,
    }))

    CombatTab:CreateSection("sec_hitbox")
    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_head_expander",
        Icon = "🔴",
        FeatureId = "headExpander",
        Default = State.headExpander,
        Callback = function(v)
            State.headExpander = v
            if not v then restoreAll() end
        end,
    }))
    CombatTab:CreateSlider({
        NameKey = "feat_head_size",
        Icon = "📏",
        FeatureId = "headExpanderSize",
        Min = 1,
        Max = 8,
        Default = State.headExpanderSize,
        Callback = function(v) State.headExpanderSize = v end,
    })

    CombatTab:CreateSection("sec_triggerbot")
    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_triggerbot",
        Icon = "⚡",
        FeatureId = "triggerbot",
        Keybind = State.keybinds.triggerbot,
        Default = State.triggerbot,
        Callback = function(v) State.triggerbot = v end,
    }))
    CombatTab:CreateSlider({
        NameKey = "feat_trigger_delay",
        Icon = "⏱️",
        FeatureId = "triggerDelay",
        Min = 0,
        Max = 300,
        Default = State.triggerDelay,
        Callback = function(v) State.triggerDelay = v end,
    })

    CombatTab:CreateSection("sec_melee")
    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_backstab",
        Icon = "🗡️",
        FeatureId = "backstab",
        Keybind = State.keybinds.backstab,
        Default = State.backstab,
        Callback = function(v) State.backstab = v end,
    }))

    local WeaponTab = Window:CreateTab("tab_weapon", "🔫")
    WeaponTab:CreateSection("sec_recoil")
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_recoil",
        Icon = "🎯",
        FeatureId = "noRecoil",
        Default = State.noRecoil,
        Callback = function(v) State.noRecoil = v end,
    }))
    WeaponTab:CreateSection("sec_firerate")
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_rapid_fire",
        Icon = "⚡",
        FeatureId = "rapidFire",
        Default = State.rapidFire,
        Callback = function(v) State.rapidFire = v end,
    }))
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_fast_reload",
        Icon = "🔄",
        FeatureId = "fastReload",
        Default = State.fastReload,
        Callback = function(v)
            State.fastReload = v
            if not v then
                for value, original in pairs(reloadOriginals) do
                    pcall(function() value.Value = original end)
                end
                reloadOriginals = {}
            end
        end,
    }))
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_insta_reload",
        Icon = "💨",
        FeatureId = "instaReload",
        Default = State.instaReload,
        Callback = function(v) State.instaReload = v end,
    }))
    WeaponTab:CreateSection("sec_auto")
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_auto_shoot",
        Icon = "🔥",
        FeatureId = "autoShoot",
        Default = State.autoShoot,
        Callback = function(v) State.autoShoot = v end,
    }))
    WeaponTab:CreateSlider({
        NameKey = "feat_auto_shoot_fov",
        Icon = "📐",
        FeatureId = "autoShootFov",
        Min = 30,
        Max = 300,
        Default = State.autoShootFov,
        Callback = function(v) State.autoShootFov = v end,
    })

    local MoveTab = Window:CreateTab("tab_movement", "🏃")
    MoveTab:CreateSection("sec_speed")
    MoveTab:CreateToggle(hookKeybind({
        NameKey = "feat_speed",
        Icon = "⚡",
        FeatureId = "speed",
        Default = State.speed,
        Callback = function(v)
            State.speed = v
            if not v then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = 16 end
            end
        end,
    }))
    MoveTab:CreateSlider({
        NameKey = "feat_speed_value",
        Icon = "📏",
        FeatureId = "speedValue",
        Min = 16,
        Max = 300,
        Default = State.speedValue,
        Callback = function(v) State.speedValue = v end,
    })
    MoveTab:CreateSection("sec_jump")
    MoveTab:CreateToggle(hookKeybind({
        NameKey = "feat_infinite_jump",
        Icon = "🦘",
        FeatureId = "airJump",
        Keybind = State.keybinds.airJump,
        Default = State.airJump,
        Callback = function(v)
            State.airJump = v
            if v then startAirJump() else stopAirJump() end
        end,
    }))
    MoveTab:CreateSection("sec_anti_afk")
    MoveTab:CreateToggle(hookKeybind({
        NameKey = "feat_anti_afk",
        Icon = "🛡️",
        FeatureId = "antiAfk",
        Default = State.antiAfk,
        Callback = function(v) State.antiAfk = v end,
    }))

    local VisualsTab = Window:CreateTab("tab_visuals", "👁️")
    VisualsTab:CreateSection("sec_esp")
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_player_esp",
        Icon = "👤",
        FeatureId = "esp",
        Default = State.esp,
        Callback = function(v)
            State.esp = v
            if v then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then createESP(p) end
                end
            else
                clearAllESP()
            end
        end,
    }))
    VisualsTab:CreateSlider({
        NameKey = "feat_max_distance",
        Icon = "📐",
        FeatureId = "espMaxDistance",
        Min = 100,
        Max = 10000,
        Default = State.espMaxDistance,
        Callback = function(v) State.espMaxDistance = v end,
    })
    VisualsTab:CreateSection("sec_esp_modules")
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_box",
        Icon = "🔲",
        FeatureId = "espBox",
        Default = State.espBox,
        Callback = function(v) State.espBox = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_name",
        Icon = "🏷️",
        FeatureId = "espName",
        Default = State.espName,
        Callback = function(v) State.espName = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_distance",
        Icon = "📏",
        FeatureId = "espDistance",
        Default = State.espDistance,
        Callback = function(v) State.espDistance = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_health",
        Icon = "❤️",
        FeatureId = "espHealth",
        Default = State.espHealth,
        Callback = function(v) State.espHealth = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_tracer",
        Icon = "📈",
        FeatureId = "espTracer",
        Default = State.espTracer,
        Callback = function(v) State.espTracer = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_headdot",
        Icon = "⚪",
        FeatureId = "espHeadDot",
        Default = State.espHeadDot,
        Callback = function(v) State.espHeadDot = v end,
    }))
    VisualsTab:CreateSection("sec_environment")
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_low_graphics",
        Icon = "📉",
        FeatureId = "lowGraphics",
        Default = State.lowGraphics,
        Callback = function(v)
            State.lowGraphics = v
            applyLowGraphics(v)
        end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_shadows",
        Icon = "🌑",
        FeatureId = "noShadows",
        Default = State.noShadows,
        Callback = function(v)
            State.noShadows = v
            applyNoShadows(v)
        end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_fog",
        Icon = "🌫️",
        FeatureId = "noFog",
        Default = State.noFog,
        Callback = function(v)
            State.noFog = v
            applyNoFog(v)
        end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_particles",
        Icon = "✨",
        FeatureId = "noParticles",
        Default = State.noParticles,
        Callback = function(v)
            State.noParticles = v
            applyNoParticles(v)
        end,
    }))

    -- ========================================================
    -- LANGUAGE TAB
    -- ========================================================

    local LangTab = Window:CreateTab("tab_language", "🌐")
    LangTab:CreateSection("sec_languages")
    LangTab:CreateLabel({ TextKey = "lang_desc" })
    for _, lang in ipairs(UI.Languages) do
        LangTab:CreateButton({
            Name = lang.name,
            Callback = function()
                State.language = lang.code
                UI:setLanguage(lang.code)
                Window:Notify(
                    tr("tab_language"),
                    string.format(tr("notify_lang_changed"), UI:getLanguageName(lang.code)),
                    3,
                    "info"
                )
            end,
        })
    end

    -- ========================================================
    -- SETTINGS TAB
    -- ========================================================

    local SettingsTab = Window:CreateTab("tab_settings", "⚙️")
    SettingsTab:CreateSection("sec_create_config")

    local configInputFrame = Instance.new("Frame", SettingsTab.container)
    configInputFrame.Size = UDim2.new(1, -10, 0, 38)
    configInputFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    configInputFrame.BorderSizePixel = 0
    Instance.new("UICorner", configInputFrame).CornerRadius = UDim.new(0, 8)

    local cInput = Instance.new("TextBox", configInputFrame)
    cInput.Size = UDim2.new(1, -20, 1, -8)
    cInput.Position = UDim2.new(0, 10, 0, 4)
    cInput.BackgroundTransparency = 1
    cInput.Font = Enum.Font.GothamMedium
    cInput.TextSize = 12
    cInput.TextColor3 = Color3.fromRGB(240, 240, 245)
    cInput.PlaceholderColor3 = Color3.fromRGB(90, 90, 105)
    cInput.Text = ""
    cInput.ClearTextOnFocus = false
    cInput.TextXAlignment = Enum.TextXAlignment.Left
    UI:registerUpdater(function() cInput.PlaceholderText = tr("placeholder_config") end)
    cInput.PlaceholderText = tr("placeholder_config")

    SettingsTab:CreateSection("sec_saved_configs")
    local configListFrame = Instance.new("Frame", SettingsTab.container)
    configListFrame.Size = UDim2.new(1, -10, 0, 150)
    configListFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    configListFrame.BorderSizePixel = 0
    Instance.new("UICorner", configListFrame).CornerRadius = UDim.new(0, 8)

    local configScroll = Instance.new("ScrollingFrame", configListFrame)
    configScroll.Size = UDim2.new(1, -12, 1, -12)
    configScroll.Position = UDim2.new(0, 6, 0, 6)
    configScroll.BackgroundTransparency = 1
    configScroll.BorderSizePixel = 0
    configScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    configScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    configScroll.ScrollBarThickness = 3
    configScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 255)
    local configListLayout = Instance.new("UIListLayout", configScroll)
    configListLayout.Padding = UDim.new(0, 4)

    local function refreshConfigList()
        for _, child in ipairs(configScroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("Frame") then child:Destroy() end
        end
        local configs = listConfigs()
        local currentAutoload = getAutoload()
        if #configs == 0 then
            local empty = Instance.new("TextLabel", configScroll)
            empty.Size = UDim2.new(1, 0, 0, 30)
            empty.BackgroundTransparency = 1
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 11
            empty.TextColor3 = Color3.fromRGB(90, 90, 105)
            empty.Text = tr("no_configs")
            return
        end
        for _, name in ipairs(configs) do
            local entry = Instance.new("Frame", configScroll)
            entry.Size = UDim2.new(1, -4, 0, 32)
            entry.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
            entry.BorderSizePixel = 0
            Instance.new("UICorner", entry).CornerRadius = UDim.new(0, 6)

            local nameLbl = Instance.new("TextLabel", entry)
            nameLbl.Size = UDim2.new(0.5, 0, 1, 0)
            nameLbl.Position = UDim2.new(0, 10, 0, 0)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 11
            nameLbl.TextColor3 = (currentAutoload == name) and Color3.fromRGB(255, 180, 50) or Color3.fromRGB(240, 240, 245)
            nameLbl.Text = (currentAutoload == name and "⚡ " or "") .. name
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left

            local loadBtn = Instance.new("TextButton", entry)
            loadBtn.Size = UDim2.new(0, 50, 0, 22)
            loadBtn.Position = UDim2.new(1, -110, 0.5, -11)
            loadBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
            loadBtn.Text = tr("btn_load")
            loadBtn.Font = Enum.Font.GothamBold
            loadBtn.TextSize = 10
            loadBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
            loadBtn.AutoButtonColor = false
            Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 4)
            loadBtn.MouseButton1Click:Connect(function()
                loadConfigNamed(name)
                refreshConfigList()
            end)

            local autoBtn = Instance.new("TextButton", entry)
            autoBtn.Size = UDim2.new(0, 22, 0, 22)
            autoBtn.Position = UDim2.new(1, -55, 0.5, -11)
            autoBtn.BackgroundColor3 = (currentAutoload == name) and Color3.fromRGB(255, 180, 50) or Color3.fromRGB(35, 35, 45)
            autoBtn.Text = "⚡"
            autoBtn.Font = Enum.Font.GothamBold
            autoBtn.TextSize = 11
            autoBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
            autoBtn.AutoButtonColor = false
            Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 4)
            autoBtn.MouseButton1Click:Connect(function()
                if currentAutoload == name then clearAutoload() else setAutoload(name) end
                refreshConfigList()
            end)

            local delBtn = Instance.new("TextButton", entry)
            delBtn.Size = UDim2.new(0, 22, 0, 22)
            delBtn.Position = UDim2.new(1, -28, 0.5, -11)
            delBtn.BackgroundColor3 = Color3.fromRGB(60, 15, 20)
            delBtn.Text = "x"
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 14
            delBtn.TextColor3 = Color3.fromRGB(255, 40, 40)
            delBtn.AutoButtonColor = false
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
            delBtn.MouseButton1Click:Connect(function()
                deleteConfigNamed(name)
                refreshConfigList()
            end)
        end
    end

    cInput.FocusLost:Connect(function(enterPressed)
        if enterPressed and cInput.Text ~= "" then
            saveConfigNamed(cInput.Text)
            cInput.Text = ""
            refreshConfigList()
        end
    end)

    SettingsTab:CreateButton({
        NameKey = "btn_refresh",
        Callback = function()
            refreshConfigList()
            Window:Notify(tr("tab_settings"), tr("notify_refreshed"), 2, "info")
        end,
    })

    SettingsTab:CreateButton({
        NameKey = "btn_disable_autoload",
        Callback = function()
            clearAutoload()
            refreshConfigList()
        end,
    })

    refreshConfigList()
    UI:onLanguageChanged(refreshConfigList)

    SettingsTab:CreateSection("sec_optimizations")
    SettingsTab:CreateButton({
        NameKey = "btn_max_fps",
        Callback = function()
            State.lowGraphics = true; applyLowGraphics(true)
            State.noShadows = true; applyNoShadows(true)
            State.noFog = true; applyNoFog(true)
            State.noParticles = true; applyNoParticles(true)
            Window:Notify(tr("sec_optimizations"), tr("notify_boost_on"), 3, "success")
        end,
    })

    SettingsTab:CreateButton({
        NameKey = "btn_reset_opt",
        Callback = function()
            State.lowGraphics = false; applyLowGraphics(false)
            State.noShadows = false; applyNoShadows(false)
            State.noFog = false; applyNoFog(false)
            State.noParticles = false; applyNoParticles(false)
            Window:Notify(tr("sec_optimizations"), tr("notify_opt_reset"), 3, "info")
        end,
    })

    SettingsTab:CreateSection("sec_danger")
    SettingsTab:CreateButton({
        NameKey = "btn_unload",
        Danger = true,
        Callback = function()
            UNLOADED = true
            restoreAll()
            clearAllESP()
            stopAirJump()
            for value, original in pairs(reloadOriginals) do
                pcall(function() value.Value = original end)
            end
            reloadOriginals = {}
            if fovCircle and fovCircle.Remove then
                pcall(function() fovCircle:Remove() end)
            end
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = 16
                hum.JumpPower = 50
            end
            if silentOriginalCam then
                Camera.CFrame = silentOriginalCam
                silentOriginalCam = nil
            end
            applyLowGraphics(false)
            applyNoShadows(false)
            applyNoFog(false)
            applyNoParticles(false)
            Window:Notify(tr("btn_unload"), tr("notify_unloaded"), 2, "warning")
            task.wait(0.3)
            Window:Destroy()
        end,
    })

    -- ========================================================
    -- CREDITS
    -- ========================================================

    local CreditsTab = Window:CreateTab("tab_credits", "➕")
    CreditsTab:CreateSection("sec_founder")
    CreditsTab:CreateLabel({ TextKey = "credits_founder", Color = Color3.fromRGB(255, 50, 50) })
    CreditsTab:CreateSection("sec_community")
    CreditsTab:CreateLabel({ TextKey = "credits_discord", Color = Color3.fromRGB(88, 101, 242) })
    CreditsTab:CreateButton({
        NameKey = "btn_copy_discord",
        Callback = function()
            if setclipboard then
                pcall(function() setclipboard("https://discord.gg/j3TkJh6uYp") end)
                Window:Notify(tr("btn_copy_discord"), tr("notify_copied"), 3, "success")
            end
        end,
    })
    CreditsTab:CreateSection("sec_version")
    CreditsTab:CreateLabel({ Text = FULL_VERSION, Color = Color3.fromRGB(140, 140, 155) })
    CreditsTab:CreateLabel({ TextKey = "credits_copyright", Color = Color3.fromRGB(90, 90, 105) })

    -- ========================================================
    -- FINAL INIT
    -- ========================================================

    UI:setLanguage(State.language or "en")
    refreshConfigList()

    task.defer(function()
        local autoloadName = getAutoload()
        if autoloadName then
            task.wait(1)
            loadConfigNamed(autoloadName)
            refreshConfigList()
        end
    end)

    Window:Notify(tr("window_title"), tr("notify_arsenal_loaded"), 4, "success")
    print("[BetaX] " .. FULL_VERSION .. " loaded!")
end

getgenv().BetaX_Embedded_GAME_NAME = "arsenal"
getgenv().BetaX_Embedded_GAME_MODULE = Arsenal
return Arsenal
]====]
local _LOADER_SRC = [====[
-- ============================================================
-- BetaXLoader.lua
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local BASE_URL = "https://raw.githubusercontent.com/qualquerumapessoa913-ops/BetaX/Moon-Angel/dist/"

if getgenv().BetaX_Unload and type(getgenv().BetaX_Unload) == "function" then
    pcall(getgenv().BetaX_Unload)
    getgenv().BetaX_Unload = nil
end

local function extractFileFromError(err)
    local s = tostring(err or "")
    local file, line = s:match("([%w_%-%./\\]+%.lua):(%d+)")
    if file then return file, tonumber(line) end
    file, line = s:match("([%w_%-%./\\]+%.luau):(%d+)")
    if file then return file, tonumber(line) end
    return "BetaXLoader.lua", nil
end

local function fetch(url)
    local ok, src = pcall(function()
        if game.HttpGetAsync then return game:HttpGetAsync(url) end
        return game:HttpGet(url)
    end)
    if not ok or not src or src == "" then return nil, "HTTP failed: " .. tostring(src) end
    if src:sub(1, 3) == "404" or src:find("404: Not Found", 1, true) then return nil, "404: " .. url end
    if src:lower():find("<!doctype html", 1, true) then return nil, "HTML instead of Lua: " .. url end
    return src
end

local function loadUI()
    if getgenv().BetaX_Embedded_UI then return getgenv().BetaX_Embedded_UI end
    if _G.BetaX_Embedded_UI then return _G.BetaX_Embedded_UI end
    local src, err = fetch(BASE_URL .. "BetaXUI.lua")
    if not src then return nil, "BetaXUI.lua", tostring(err) end
    local fn, cerr = loadstring(src, "BetaXUI.lua")
    if not fn then return nil, "BetaXUI.lua", tostring(cerr) end
    local ok, res = xpcall(fn, debug.traceback)
    if not ok then return nil, "BetaXUI.lua", res end
    return res
end

local UI, uiFile, uiErr = loadUI()
if not UI then
    warn("[BetaX] Failed to load " .. tostring(uiFile) .. ":\n" .. tostring(uiErr))
    local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local sg = Instance.new("ScreenGui")
        sg.Name = "BetaX_Error"
        sg.ResetOnSpawn = false
        sg.Parent = pg
        local f = Instance.new("Frame", sg)
        f.Size = UDim2.new(0, 360, 0, 90)
        f.Position = UDim2.new(0.5, -180, 0, 40)
        f.BackgroundColor3 = Color3.fromRGB(40, 12, 12)
        f.BorderSizePixel = 0
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(1, -20, 1, -10)
        l.Position = UDim2.new(0, 10, 0, 5)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamBold
        l.TextSize = 11
        l.TextColor3 = Color3.fromRGB(255, 120, 120)
        l.TextWrapped = true
        l.Text = "BetaX Error in " .. tostring(uiFile) .. "\n" .. tostring(uiErr)
    end
    return
end

local GAMES = { [286090429] = "arsenal" }

local function loadGameModule(gameName)
    local targetFile = "games/" .. gameName .. ".lua"
    if getgenv().BetaX_Embedded_GAME_NAME == gameName then
        if getgenv().BetaX_Embedded_GAME_MODULE then
            return getgenv().BetaX_Embedded_GAME_MODULE, targetFile
        end
        if getgenv().BetaX_Embedded_GAME_SOURCE then
            local fn, err = loadstring(getgenv().BetaX_Embedded_GAME_SOURCE, targetFile)
            if not fn then return nil, targetFile, "Compile error: " .. tostring(err) end
            local ok, res = xpcall(fn, debug.traceback)
            if not ok then return nil, targetFile, res end
            return res, targetFile
        end
    end
    local src, err = fetch(BASE_URL .. targetFile)
    if not src then return nil, targetFile, tostring(err) end
    local fn, cerr = loadstring(src, targetFile)
    if not fn then return nil, targetFile, "Compile error: " .. tostring(cerr) end
    local ok, res = xpcall(fn, debug.traceback)
    if not ok then return nil, targetFile, res end
    return res, targetFile
end

local gameName = GAMES[game.PlaceId]
if not gameName then
    UI:ShowError("BetaXLoader.lua", "Unsupported PlaceId: " .. tostring(game.PlaceId))
    return
end

local Compat = {
    IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
    setclipboard = function(text)
        if setclipboard then pcall(function() setclipboard(text) end) end
    end,
}

local ctx = { Language = {}, UI = UI, Compat = Compat, gameName = gameName }

task.spawn(function()
    local mod, modFile, modErr = loadGameModule(gameName)
    if not mod then
        UI:ShowError(modFile or ("games/" .. gameName .. ".lua"), modErr)
        return
    end

    local ok, initErr = xpcall(function()
        if type(mod) == "table" and type(mod.Init) == "function" then
            mod.Init(ctx)
        elseif type(mod) == "function" then
            mod(ctx)
        else
            error("Invalid module format in " .. tostring(modFile))
        end
    end, debug.traceback)

    if not ok then
        local file, line = extractFileFromError(initErr)
        local label = file
        if line then label = file .. ":" .. tostring(line) end
        UI:ShowError(label, initErr)
    else
        print("[BetaX] " .. gameName .. " initialized successfully.")
    end
end)

getgenv().BetaX_Unload = function()
    if UI._window and UI._window.Destroy then
        pcall(function() UI._window:Destroy() end)
    else
        local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
        if gui then gui:Destroy() end
    end
    print("[BetaX] Unloaded.")
end
_G.__BETAX_UNLOAD = getgenv().BetaX_Unload

print("[BetaX] Loader ready. PlaceId: " .. tostring(game.PlaceId))
]====]
local _ok, _err = xpcall(function()
    local uiFn, uiErr = loadstring(_UI_SRC, "BetaXUI.lua")
    if not uiFn then error("Compile error in BetaXUI.lua: " .. tostring(uiErr)) end
    local okUi, uiObj = xpcall(uiFn, debug.traceback)
    if not okUi then error("Runtime error in BetaXUI.lua:\n" .. tostring(uiObj)) end
    getgenv().BetaX_Embedded_UI = uiObj
    getgenv().BetaX_Embedded_GAME_NAME = "arsenal"
    getgenv().BetaX_Embedded_GAME_SOURCE = _GAME_SRC
    local loaderFn, loaderErr = loadstring(_LOADER_SRC, "BetaXLoader.lua")
    if not loaderFn then error("Compile error in BetaXLoader.lua: " .. tostring(loaderErr)) end
    local okL, runL = xpcall(loaderFn, debug.traceback)
    if not okL then error("Runtime error in BetaXLoader.lua:\n" .. tostring(runL)) end
end, debug.traceback)
if not _ok then
    warn("[BetaX] Bundle Error:\n" .. tostring(_err))
end