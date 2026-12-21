-- ============================================================
-- BetaXUI.lua
-- ============================================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local LOGO_ASSET_ID = 0
local LOGO_FILE = "BetaXXMASLogo.png"
local LOGO_B64 = ""

local function pickFont(bold)
    local ok, f = pcall(function()
        if bold then
            return Enum.Font.BuilderSansBold
        end
        return Enum.Font.BuilderSans
    end)
    if ok and f then return f end
    return bold and Enum.Font.GothamBold or Enum.Font.GothamSemibold
end

local function pickFontExtra()
    local ok, f = pcall(function()
        return Enum.Font.BuilderSansExtraBold
    end)
    if ok and f then return f end
    return pickFont(true)
end

local Theme = {
    Bg          = Color3.fromRGB(8, 11, 17),
    BgDeep      = Color3.fromRGB(5, 7, 11),
    Surface     = Color3.fromRGB(14, 19, 29),
    Surface2    = Color3.fromRGB(21, 29, 43),
    Surface3    = Color3.fromRGB(30, 41, 58),
    Border      = Color3.fromRGB(40, 56, 80),
    BorderLight = Color3.fromRGB(66, 92, 128),
    Primary     = Color3.fromRGB(255, 58, 76),
    Primary2    = Color3.fromRGB(255, 96, 110),
    Gold        = Color3.fromRGB(255, 208, 102),
    Gold2       = Color3.fromRGB(255, 172, 52),
    Emerald     = Color3.fromRGB(46, 230, 166),
    Emerald2    = Color3.fromRGB(20, 188, 130),
    Ice         = Color3.fromRGB(108, 229, 255),
    Ice2        = Color3.fromRGB(66, 170, 255),
    Danger      = Color3.fromRGB(255, 76, 96),
    Warning     = Color3.fromRGB(255, 196, 84),
    Info        = Color3.fromRGB(120, 190, 255),
    Text        = Color3.fromRGB(244, 248, 255),
    TextDim     = Color3.fromRGB(152, 168, 190),
    TextMuted   = Color3.fromRGB(92, 108, 132),
    Snow        = Color3.fromRGB(242, 250, 255),
    Font        = pickFont(false),
    FontBold    = pickFont(true),
    FontExtra   = pickFontExtra(),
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
    "notify_keybind_blocked","notify_keybind_in_use","notify_k_reserved","msg_key_in_use",
    "feat_fov_changer","feat_fov_value"
}

local INDEX = {}
for i, k in ipairs(KEYS) do INDEX[k] = i end

local LOCALES = {
    en = "BETAX|Loading...|Combat|Weapon|Movement|Visuals|Settings|Language|Credits|AIM|HITBOX|TRIGGERBOT|MELEE|RECOIL|FIRE RATE|AUTO|SPEED|JUMP|ANTI-AFK|ESP|ESP MODULES|ENVIRONMENT|CREATE CONFIG|SAVED CONFIGS|OPTIMIZATIONS|DANGER ZONE|BetaX Team|COMMUNITY|VERSION|LANGUAGES|Silent Headshot|Silent FOV|Aimbot|Aimbot Mode|Aimbot FOV|Wall Check|Head Expander|Head Size|Backstab|Triggerbot|Trigger Delay|No Recoil|Rapid Fire|Fast Reload|Insta Reload|Auto Shoot|Auto Shoot FOV|Speed|Speed Value|Infinite Jump|Anti-AFK|Player ESP|ESP Box|ESP Name|ESP Distance|ESP Health|ESP Tracer|ESP Head Dot|Max Distance|Low Graphics|No Shadows|No Fog|No Particles|Config name + Enter to save...|No configs saved yet.|Load|Refresh List|Disable Autoload|Max FPS Boost|Reset Optimizations|Unload Script|Saved: %s|Loaded: %s|Error|Failed to save|Config not found|Corrupted|Deleted: %s|Autoload set: %s|Autoload disabled|All optimizations ON|Optimizations reset|Script unloaded|Config list updated|Discord link copied!|Sr Red|discord.gg/j3TkJh6uYp|Copy Discord Link|© 2026 Sr Red|Click a language to translate the entire interface.|Language set to %s|Arsenal loaded successfully|Legit|Normal|Key|Unsupported game|Keybind Blocked|Keybind In Use|K is reserved for Minimize|%s is already bound to: %s|FOV Changer|FOV Value",
    pt = "BETAX|Carregando...|Combat|Arma|Movimento|Visual|Config|Idioma|Créditos|MIRA|HITBOX|TRIGGERBOT|CORPO A CORPO|RECUO|CADÊNCIA|AUTO|VELOCIDADE|PULO|ANTI-AFK|ESP|MÓDULOS ESP|AMBIENTE|CRIAR CONFIG|CONFIGS SALVOS|OTIMIZAÇÕES|ZONA DE PERIGO|FUNDADOR & DEV|COMUNIDADE|VERSÃO|IDIOMAS|Silent Headshot|FOV Silent|Aimbot|Modo Aimbot|FOV Aimbot|Wall Check|Head Expander|Tamanho Cabeça|Backstab|Triggerbot|Delay Trigger|Sem Recuo|Rapid Fire|Reload Rápido|Insta Reload|Auto Shoot|FOV Auto Shoot|Velocidade|Valor Velocidade|Pulo Infinito|Anti-AFK|ESP Jogador|ESP Caixa|ESP Nome|ESP Distância|ESP Vida|ESP Tracer|ESP Ponto Cabeça|Distância Máx|Gráficos Baixos|Sem Sombras|Sem Névoa|Sem Partículas|Nome do config + Enter para salvar...|Nenhum config salvo ainda.|Carregar|Atualizar Lista|Desativar Autoload|Boost FPS Máx|Resetar Otimizações|Descarregar Script|Salvo: %s|Carregado: %s|Erro|Falha ao salvar|Config não encontrado|Corrompido|Deletado: %s|Autoload definido: %s|Autoload desativado|Todas otimizações ON|Otimizações resetadas|Script descarregado|Lista de configs atualizada|Link do Discord copiado!|Sr Red|discord.gg/j3TkJh6uYp|Copiar Link Discord|© 2026 Sr Red|Clique em um idioma para traduzir toda a interface.|Idioma definido para %s|Arsenal carregado com sucesso|Legit|Normal|Tecla|Jogo não suportado|Keybind Bloqueada|Keybind Em Uso|K reservada para Minimizar|%s já está em: %s|Alterar FOV|Valor do FOV",
    es = "BETAX|Cargando...|Combate|Arma|Movimiento|Visuales|Ajustes|Idioma|Créditos|APUNTADO|HITBOX|TRIGGERBOT|CUERPO A CUERPO|RETROCESO|CADENCIA|AUTO|VELOCIDAD|SALTO|ANTI-AFK|ESP|MÓDULOS ESP|ENTORNO|CREAR CONFIG|CONFIGS GUARDADOS|OPTIMIZACIONES|ZONA DE PELIGRO|FUNDADOR & DEV|COMUNIDAD|VERSIÓN|IDIOMAS|Silent Headshot|FOV Silent|Aimbot|Modo Aimbot|FOV Aimbot|Wall Check|Head Expander|Tamaño Cabeza|Backstab|Triggerbot|Retardo Trigger|Sin Retroceso|Rapid Fire|Recarga Rápida|Insta Recarga|Auto Shoot|FOV Auto Shoot|Velocidad|Valor Velocidad|Salto Infinito|Anti-AFK|ESP Jugador|ESP Caja|ESP Nombre|ESP Distancia|ESP Vida|ESP Tracer|ESP Punto Cabeza|Distancia Máx|Gráficos Bajos|Sin Sombras|Sin Niebla|Sin Partículas|Nombre config + Enter para guardar...|Aún no hay configs guardados.|Cargar|Actualizar Lista|Desactivar Autoload|Boost FPS Máx|Restablecer Optimizaciones|Descargar Script|Guardado: %s|Cargado: %s|Error|Error al guardar|Config no encontrado|Corrupto|Eliminado: %s|Autoload establecido: %s|Autoload desactivado|Todas optimizaciones ON|Optimizaciones restablecidas|Script descargado|Lista de configs actualizada|¡Enlace de Discord copiado!|Sr Red|discord.gg/j3TkJh6uYp|Copiar Enlace Discord|© 2026 Sr Red|Haz clic en un idioma para traducir toda la interfaz.|Idioma establecido a %s|Arsenal cargado correctamente|Legit|Normal|Tecla|Juego no soportado|Keybind Bloqueada|Keybind En Uso|K reservada para Minimizar|%s ya está en: %s|Cambiar FOV|Valor FOV",
    fr = "BETAX|Chargement...|Combat|Arme|Mouvement|Visuels|Paramètres|Langue|Crédits|VISÉE|HITBOX|TRIGGERBOT|MÊLÉE|RECUL|CADENCE|AUTO|VITESSE|SAUT|ANTI-AFK|ESP|MODULES ESP|ENVIRONNEMENT|CRÉER CONFIG|CONFIGS SAUVEGARDÉES|OPTIMISATIONS|ZONE DANGER|FONDATEUR & DEV|COMMUNAUTÉ|VERSION|LANGUES|Silent Headshot|FOV Silent|Aimbot|Mode Aimbot|FOV Aimbot|Wall Check|Head Expander|Taille Tête|Backstab|Triggerbot|Délai Trigger|Sans Recul|Rapid Fire|Rechargement Rapide|Insta Rechargement|Auto Shoot|FOV Auto Shoot|Vitesse|Valeur Vitesse|Saut Infini|Anti-AFK|ESP Joueur|ESP Boîte|ESP Nom|ESP Distance|ESP Vie|ESP Tracer|ESP Point Tête|Distance Max|Graphismes Bas|Sans Ombres|Sans Brouillard|Sans Particules|Nom config + Entrée pour sauvegarder...|Aucun config sauvegardé.|Charger|Actualiser Liste|Désactiver Autoload|Boost FPS Max|Réinitialiser Optimisations|Décharger Script|Sauvegardé: %s|Chargé: %s|Erreur|Échec de sauvegarde|Config introuvable|Corrompu|Supprimé: %s|Autoload défini: %s|Autoload désactivé|Toutes optimisations ON|Optimisations réinitialisées|Script déchargé|Liste des configs mise à jour|Lien Discord copié!|Sr Red|discord.gg/j3TkJh6uYp|Copier Lien Discord|© 2026 Sr Red|Cliquez sur une langue pour traduire toute l'interface.|Langue définie sur %s|Arsenal chargé avec succès|Legit|Normal|Touche|Jeu non supporté|Keybind Bloquée|Keybind Utilisée|K réservée pour Minimiser|%s est déjà sur: %s|Changeur FOV|Valeur FOV",
    de = "BETAX|Laden...|Kampf|Waffe|Bewegung|Visuell|Einstellungen|Sprache|Credits|ZIELEN|HITBOX|TRIGGERBOT|NAHKAMPF|RÜCKSTOSS|FEUERRATE|AUTO|GESCHWINDIGKEIT|SPRUNG|ANTI-AFK|ESP|ESP MODULE|UMGEBUNG|CONFIG ERSTELLEN|GESPEICHERTE CONFIGS|OPTIMIERUNGEN|GEFAHRENZONE|GRÜNDER & DEV|COMMUNITY|VERSION|SPRACHEN|Silent Headshot|Silent FOV|Aimbot|Aimbot Modus|Aimbot FOV|Wall Check|Head Expander|Kopfgröße|Backstab|Triggerbot|Trigger Verzögerung|Kein Rückstoß|Rapid Fire|Schnelles Nachladen|Insta Nachladen|Auto Shoot|Auto Shoot FOV|Geschwindigkeit|Geschwindigkeitswert|Unendlich Springen|Anti-AFK|Spieler ESP|ESP Box|ESP Name|ESP Distanz|ESP Leben|ESP Tracer|ESP Kopfpunkt|Max Distanz|Niedrige Grafik|Keine Schatten|Kein Nebel|Keine Partikel|Config Name + Enter zum Speichern...|Noch keine Configs gespeichert.|Laden|Liste Aktualisieren|Autoload Deaktivieren|Max FPS Boost|Optimierungen Zurücksetzen|Script Entladen|Gespeichert: %s|Geladen: %s|Fehler|Speichern fehlgeschlagen|Config nicht gefunden|Beschädigt|Gelöscht: %s|Autoload gesetzt: %s|Autoload deaktiviert|Alle Optimierungen AN|Optimierungen zurückgesetzt|Script entladen|Config Liste aktualisiert|Discord Link kopiert!|Sr Red|discord.gg/j3TkJh6uYp|Discord Link Kopieren|© 2026 Sr Red|Klicke auf eine Sprache, um die gesamte Oberfläche zu übersetzen.|Sprache auf %s gesetzt|Arsenal erfolgreich geladen|Legit|Normal|Taste|Spiel nicht unterstützt|Keybind Blockiert|Keybind Belegt|K reserviert für Minimieren|%s ist bereits belegt: %s|FOV-Änderer|FOV-Wert",
    it = "BETAX|Caricamento...|Combattimento|Arma|Movimento|Visivi|Impostazioni|Lingua|Crediti|MIRA|HITBOX|TRIGGERBOT|MISCHIA|RINCOLLO|CADENZA|AUTO|VELOCITÀ|SALTO|ANTI-AFK|ESP|MODULI ESP|AMBIENTE|CREA CONFIG|CONFIG SALVATI|OTTIMIZZAZIONI|ZONA PERICOLO|FONDATORE & DEV|COMUNITÀ|VERSIONE|LINGUE|Silent Headshot|FOV Silent|Aimbot|Modalità Aimbot|FOV Aimbot|Wall Check|Head Expander|Dimensione Testa|Backstab|Triggerbot|Ritardo Trigger|Nessun Rinculo|Rapid Fire|Ricarica Rapida|Insta Ricarica|Auto Shoot|FOV Auto Shoot|Velocità|Valore Velocità|Salto Infinito|Anti-AFK|ESP Giocatore|ESP Box|ESP Nome|ESP Distanza|ESP Vita|ESP Tracer|ESP Punto Testa|Distanza Max|Grafica Bassa|Senza Ombre|Senza Nebbia|Senza Particelle|Nome config + Invio per salvare...|Nessun config salvato.|Carica|Aggiorna Lista|Disattiva Autoload|Boost FPS Max|Ripristina Ottimizzazioni|Scarica Script|Salvato: %s|Caricato: %s|Errore|Salvataggio fallito|Config non trovato|Corrotto|Eliminato: %s|Autoload impostato: %s|Autoload disattivato|Tutte ottimizzazioni ON|Ottimizzazioni ripristinate|Script scaricato|Lista config aggiornata|Link Discord copiato!|Sr Red|discord.gg/j3TkJh6uYp|Copia Link Discord|© 2026 Sr Red|Clicca una lingua per tradurre l'intera interfaccia.|Lingua impostata su %s|Arsenal caricato correttamente|Legit|Normal|Tasto|Gioco non supportato|Keybind Bloccata|Keybind In Uso|K riservata per Minimizzare|%s è già su: %s|Cambia FOV|Valore FOV",
    ru = "BETAX|Загрузка...|Бой|Оружие|Движение|Визуал|Настройки|Язык|Титры|ПРИЦЕЛ|ХИТБОКС|ТРИГГЕРБОТ|БЛИЖНИЙ БОЙ|ОТДАЧА|СКОРОСТРЕЛЬНОСТЬ|АВТО|СКОРОСТЬ|ПРЫЖОК|АНТИ-АФК|ESP|МОДУЛИ ESP|ОКРУЖЕНИЕ|СОЗДАТЬ КОНФИГ|СОХРАНЕННЫЕ КОНФИГИ|ОПТИМИЗАЦИЯ|ОПАСНАЯ ЗОНА|ОСНОВАТЕЛЬ & РАЗРАБ|СООБЩЕСТВО|ВЕРСИЯ|ЯЗЫКИ|Silent Headshot|Silent FOV|Aimbot|Режим Aimbot|FOV Aimbot|Wall Check|Head Expander|Размер головы|Backstab|Triggerbot|Задержка триггера|Без отдачи|Rapid Fire|Быстрая перезарядка|Мгновенная перезарядка|Auto Shoot|FOV Auto Shoot|Скорость|Значение скорости|Бесконечный прыжок|Анти-АФК|ESP игрока|ESP рамка|ESP имя|ESP дистанция|ESP здоровье|ESP трейсер|ESP точка головы|Макс дистанция|Низкая графика|Без теней|Без тумана|Без частиц|Имя конфига + Enter для сохранения...|Конфигов пока нет.|Загрузить|Обновить список|Отключить автозагрузку|Макс буст FPS|Сбросить оптимизации|Выгрузить скрипт|Сохранено: %s|Загружено: %s|Ошибка|Ошибка сохранения|Конфиг не найден|Поврежден|Удалено: %s|Автозагрузка: %s|Автозагрузка отключена|Все оптимизации ВКЛ|Оптимизации сброшены|Скрипт выгружен|Список конфигов обновлен|Ссылка Discord скопирована!|Sr Red|discord.gg/j3TkJh6uYp|Копировать ссылку Discord|© 2026 Sr Red|Нажмите на язык, чтобы перевести весь интерфейс.|Язык установлен: %s|Arsenal успешно загружен|Legit|Normal|Клавиша|Игра не поддерживается|Кейбинд заблокирован|Кейбинд занят|K зарезервирована для сворачивания|%s уже назначена на: %s|Изменение FOV|Значение FOV",
    ja = "BETAX|読み込み中...|戦闘|武器|移動|視覚|設定|言語|クレジット|エイム|ヒットボックス|トリガーボット|近接|リコイル|連射速度|自動|速度|ジャンプ|アンチAFK|ESP|ESPモジュール|環境|設定作成|保存済み設定|最適化|危険ゾーン|開発者|コミュニティ|バージョン|言語一覧|サイレントヘッドショット|サイレントFOV|エイムボット|エイムボットモード|エイムボットFOV|壁チェック|ヘッド拡大|頭サイズ|バックスタブ|トリガーボット|トリガー遅延|リコイルなし|ラピッドファイア|高速リロード|即時リロード|オートシュート|オートシュートFOV|速度|速度値|無限ジャンプ|アンチAFK|プレイヤーESP|ESPボックス|ESP名前|ESP距離|ESP体力|ESPトレーサー|ESP頭ドット|最大距離|低グラフィック|影なし|霧なし|パーティクルなし|設定名 + Enterで保存...|保存された設定はありません。|読み込む|リスト更新|オートロード無効|最大FPSブースト|最適化リセット|スクリプト解除|保存: %s|読み込み: %s|エラー|保存失敗|設定が見つかりません|破損|削除: %s|オートロード設定: %s|オートロード無効|全最適化ON|最適化リセット|スクリプト解除済み|設定リスト更新済み|Discordリンクをコピーしました!|Sr Red|discord.gg/j3TkJh6uYp|Discordリンクをコピー|© 2026 Sr Red|言語をクリックするとUI全体が翻訳されます。|言語を%sに設定|Arsenalの読み込み完了|Legit|Normal|キー|未対応のゲーム|キーバインド禁止|キーバインド使用中|Kは最小化用です|%sは既に割り当て済み: %s|FOV変更|FOV値",
    ko = "BETAX|로딩 중...|전투|무기|이동|시각|설정|언어|크레딧|에임|히트박스|트리거봇|근접|반동|연사|자동|속도|점프|안티AFK|ESP|ESP 모듈|환경|설정 생성|저장된 설정|최적화|위험 구역|개발자|커뮤니티|버전|언어|사일런트 헤드샷|사일런트 FOV|에임봇|에임봇 모드|에임봇 FOV|벽 체크|헤드 확대|머리 크기|백스탭|트리거봇|트리거 지연|반동 없음|속사|빠른 재장전|즉시 재장전|오토 슛|오토 슛 FOV|속도|속도 값|무한 점프|안티AFK|플레이어 ESP|ESP 박스|ESP 이름|ESP 거리|ESP 체력|ESP 트레이서|ESP 머리점|최대 거리|저사양|그림자 없음|안개 없음|파티클 없음|설정 이름 + Enter로 저장...|저장된 설정 없음.|불러오기|목록 새로고침|오토로드 비활성화|최대 FPS 부스트|최적화 초기화|스크립트 언로드|저장됨: %s|불러옴: %s|오류|저장 실패|설정 없음|손상됨|삭제됨: %s|오토로드 설정: %s|오토로드 비활성화|모든 최적화 ON|최적화 초기화됨|스크립트 언로드됨|설정 목록 갱신됨|디스코드 링크 복사됨!|Sr Red|discord.gg/j3TkJh6uYp|디스코드 링크 복사|© 2026 Sr Red|언어를 클릭하면 전체 UI가 번역됩니다.|언어가 %s로 설정됨|Arsenal 로드 완료|Legit|Normal|키|지원되지 않는 게임|키바인드 차단|키바인드 사용 중|K는 최소화용|%s는 이미 할당됨: %s|FOV 변경|FOV 값",
    zh = "BETAX|加载中...|战斗|武器|移动|视觉|设置|语言|鸣谢|瞄准|碰撞箱|触发机器人|近战|后坐力|射速|自动|速度|跳跃|防挂机|ESP|ESP模块|环境|创建配置|已保存配置|优化|危险区域|开发者|社区|版本|语言列表|静默爆头|静默FOV|自瞄|自瞄模式|自瞄FOV|墙体检测|头部扩大|头部大小|背刺|触发机器人|触发延迟|无后坐力|快速射击|快速换弹|瞬间换弹|自动射击|自动射击FOV|速度|速度值|无限跳跃|防挂机|玩家ESP|ESP方框|ESP名称|ESP距离|ESP血量|ESP追踪线|ESP头点|最大距离|低画质|无阴影|无雾|无粒子|配置名 + Enter保存...|暂无保存的配置。|加载|刷新列表|禁用自动加载|最大FPS提升|重置优化|卸载脚本|已保存: %s|已加载: %s|错误|保存失败|找不到配置|损坏|已删除: %s|自动加载: %s|自动加载已禁用|所有优化开启|优化已重置|脚本已卸载|配置列表已刷新|Discord链接已复制!|Sr Red|discord.gg/j3TkJh6uYp|复制Discord链接|© 2026 Sr Red|点击语言即可翻译整个界面。|语言已设为 %s|Arsenal 加载成功|Legit|Normal|按键|不支持的游戏|按键绑定被阻止|按键已被使用|K保留用于最小化|%s 已绑定到: %s|FOV修改器|FOV值",
    zht = "BETAX|載入中...|戰鬥|武器|移動|視覺|設定|語言|鳴謝|瞄準|碰撞箱|觸發機器人|近戰|後座力|射速|自動|速度|跳躍|防掛機|ESP|ESP模組|環境|建立設定|已儲存設定|最佳化|危險區域|開發者|社群|版本|語言列表|靜默爆頭|靜默FOV|自瞄|自瞄模式|自瞄FOV|牆體檢測|頭部擴大|頭部大小|背刺|觸發機器人|觸發延遲|無後座力|快速射擊|快速換彈|瞬間換彈|自動射擊|自動射擊FOV|速度|速度值|無限跳躍|防掛機|玩家ESP|ESP方框|ESP名稱|ESP距離|ESP血量|ESP追蹤線|ESP頭點|最大距離|低畫質|無陰影|無霧|無粒子|設定名 + Enter儲存...|尚無儲存的設定。|載入|重新整理列表|停用自動載入|最大FPS提升|重設最佳化|卸載腳本|已儲存: %s|已載入: %s|錯誤|儲存失敗|找不到設定|損壞|已刪除: %s|自動載入: %s|自動載入已停用|所有最佳化開啟|最佳化已重設|腳本已卸載|設定列表已更新|Discord連結已複製!|Sr Red|discord.gg/j3TkJh6uYp|複製Discord連結|© 2026 Sr Red|點擊語言即可翻譯整個介面。|語言已設為 %s|Arsenal 載入成功|Legit|Normal|按鍵|不支援的遊戲|按鍵綁定被阻止|按鍵已被使用|K保留用於最小化|%s 已綁定到: %s|FOV修改器|FOV值",
    tr = "BETAX|Yükleniyor...|Savaş|Silah|Hareket|Görsel|Ayarlar|Dil|Krediler|NİŞAN|HITBOX|TRIGGERBOT|YAKIN DÖVÜŞ|GERİ TEPME|ATIŞ HIZI|OTO|HIZ|ZIPLAMA|ANTI-AFK|ESP|ESP MODÜLLERİ|ORTAM|CONFIG OLUŞTUR|KAYITLI CONFIGLER|OPTİMİZASYON|TEHLİKE BÖLGESİ|KURUCU & GELİŞTİRİCİ|TOPLULUK|SÜRÜM|DİLLER|Silent Headshot|Silent FOV|Aimbot|Aimbot Modu|Aimbot FOV|Wall Check|Head Expander|Kafa Boyutu|Backstab|Triggerbot|Trigger Gecikmesi|Geri Tepme Yok|Rapid Fire|Hızlı Şarjör|Anında Şarjör|Auto Shoot|Auto Shoot FOV|Hız|Hız Değeri|Sonsuz Zıplama|Anti-AFK|Oyuncu ESP|ESP Kutu|ESP İsim|ESP Mesafe|ESP Can|ESP İz|ESP Kafa Noktası|Maks Mesafe|Düşük Grafik|Gölge Yok|Sis Yok|Parçacık Yok|Config adı + Enter ile kaydet...|Henüz kayıtlı config yok.|Yükle|Listeyi Yenile|Autoload Kapat|Maks FPS Boost|Optimizasyonları Sıfırla|Scripti Kaldır|Kaydedildi: %s|Yüklendi: %s|Hata|Kaydetme başarısız|Config bulunamadı|Bozuk|Silindi: %s|Autoload ayarlandı: %s|Autoload kapatıldı|Tüm optimizasyonlar AÇIK|Optimizasyonlar sıfırlandı|Script kaldırıldı|Config listesi güncellendi|Discord linki kopyalandı!|Sr Red|discord.gg/j3TkJh6uYp|Discord Linkini Kopyala|© 2026 Sr Red|Tüm arayüzü çevirmek için bir dil seçin.|Dil %s olarak ayarlandı|Arsenal başarıyla yüklendi|Legit|Normal|Tuş|Desteklenmeyen oyun|Keybind Engellendi|Keybind Kullanımda|K küçültme için ayrıldı|%s zaten şurada: %s|FOV Değiştirici|FOV Değeri",
    pl = "BETAX|Ładowanie...|Walka|Broń|Ruch|Wizualne|Ustawienia|Język|Kredyty|CELOWANIE|HITBOX|TRIGGERBOT|WRĘCZ|ODRZUT|SZYBKOŚĆ STRZAŁU|AUTO|PRĘDKOŚĆ|SKOK|ANTI-AFK|ESP|MODUŁY ESP|ŚRODOWISKO|UTWÓRZ CONFIG|ZAPISANE CONFIGI|OPTYMALIZACJA|STREFA ZAGROŻENIA|ZAŁOŻYCIEL & DEV|SPOŁECZNOŚĆ|WERSJA|JĘZYKI|Silent Headshot|Silent FOV|Aimbot|Tryb Aimbot|Aimbot FOV|Wall Check|Head Expander|Rozmiar Głowy|Backstab|Triggerbot|Opóźnienie Triggera|Brak Odrzutu|Rapid Fire|Szybki Reload|Natychmiastowy Reload|Auto Shoot|Auto Shoot FOV|Prędkość|Wartość Prędkości|Nieskończony Skok|Anti-AFK|ESP Gracza|ESP Box|ESP Nazwa|ESP Odległość|ESP Życie|ESP Tracer|ESP Punkt Głowy|Maks Odległość|Niska Grafika|Brak Cieni|Brak Mgły|Brak Cząstek|Nazwa config + Enter aby zapisać...|Brak zapisanych configów.|Wczytaj|Odśwież Listę|Wyłącz Autoload|Maks Boost FPS|Reset Optymalizacji|Wyładuj Script|Zapisano: %s|Wczytano: %s|Błąd|Nie udało się zapisać|Nie znaleziono configu|Uszkodzony|Usunięto: %s|Autoload ustawiony: %s|Autoload wyłączony|Wszystkie optymalizacje ON|Optymalizacje zresetowane|Script wyładowany|Lista configów zaktualizowana|Link Discord skopiowany!|Sr Red|discord.gg/j3TkJh6uYp|Kopiuj Link Discord|© 2026 Sr Red|Kliknij język, aby przetłumaczyć cały interfejs.|Język ustawiony na %s|Arsenal załadowany pomyślnie|Legit|Normal|Klawisz|Gra nieobsługiwana|Keybind Zablokowany|Keybind W UŻYCIU|K zarezerwowane dla Minimalizacji|%s jest już przypisane do: %s|Zmiana FOV|Wartość FOV",
    nl = "BETAX|Laden...|Gevecht|Wapen|Beweging|Visueel|Instellingen|Taal|Credits|RICHTEN|HITBOX|TRIGGERBOT|NABIJ|TERUGSLAG|VUURSNELHEID|AUTO|SNELHEID|SPRONG|ANTI-AFK|ESP|ESP MODULES|OMGEVING|CONFIG MAKEN|OPGESLAGEN CONFIGS|OPTIMALISATIE|GEVARENZONE|OPRICHTER & DEV|COMMUNITY|VERSIE|TALEN|Silent Headshot|Silent FOV|Aimbot|Aimbot Modus|Aimbot FOV|Wall Check|Head Expander|Hoofdgrootte|Backstab|Triggerbot|Trigger Vertraging|Geen Terugslag|Rapid Fire|Snel Herladen|Direct Herladen|Auto Shoot|Auto Shoot FOV|Snelheid|Snelheidswaarde|Oneindige Sprong|Anti-AFK|Speler ESP|ESP Box|ESP Naam|ESP Afstand|ESP Gezondheid|ESP Tracer|ESP Hoofdpunt|Max Afstand|Lage Graphics|Geen Schaduwen|Geen Mist|Geen Deeltjes|Config naam + Enter om op te slaan...|Nog geen configs opgeslagen.|Laden|Lijst Vernieuwen|Autoload Uitschakelen|Max FPS Boost|Optimalisaties Resetten|Script Ontladen|Opgeslagen: %s|Geladen: %s|Fout|Opslaan mislukt|Config niet gevonden|Beschadigd|Verwijderd: %s|Autoload ingesteld: %s|Autoload uitgeschakeld|Alle optimalisaties AAN|Optimalisaties gereset|Script ontladen|Config lijst bijgewerkt|Discord link gekopieerd!|Sr Red|discord.gg/j3TkJh6uYp|Kopieer Discord Link|© 2026 Sr Red|Klik op een taal om de hele interface te vertalen.|Taal ingesteld op %s|Arsenal succesvol geladen|Legit|Normal|Toets|Game niet ondersteund|Keybind Geblokkeerd|Keybind In Gebruik|K gereserveerd voor Minimaliseren|%s is al gebonden aan: %s|FOV Changer|FOV Waarde",
    sv = "BETAX|Laddar...|Strid|Vapen|Rörelse|Visuellt|Inställningar|Språk|Credits|SIKTA|HITBOX|TRIGGERBOT|NÄRSTRID|REKYL|ELDRATE|AUTO|HASTIGHET|HOPP|ANTI-AFK|ESP|ESP MODULER|MILJÖ|SKAPA CONFIG|SPARADE CONFIGS|OPTIMERING|FARZON|GRUNDARE & DEV|GEMENSKAP|VERSION|SPRÅK|Silent Headshot|Silent FOV|Aimbot|Aimbot Läge|Aimbot FOV|Wall Check|Head Expander|Huvudstorlek|Backstab|Triggerbot|Trigger Fördröjning|Ingen Rekyl|Rapid Fire|Snabb Omladdning|Direkt Omladdning|Auto Shoot|Auto Shoot FOV|Hastighet|Hastighetsvärde|Oändligt Hopp|Anti-AFK|Spelare ESP|ESP Box|ESP Namn|ESP Avstånd|ESP Hälsa|ESP Tracer|ESP Huvudpunkt|Max Avstånd|Låg Grafik|Inga Skuggor|Ingen Dimma|Inga Partiklar|Config namn + Enter för att spara...|Inga sparade configs än.|Ladda|Uppdatera Lista|Inaktivera Autoload|Max FPS Boost|Återställ Optimeringar|Ladda Ur Script|Sparat: %s|Laddat: %s|Fel|Kunde inte spara|Config hittades inte|Korrupt|Borttaget: %s|Autoload inställt: %s|Autoload inaktiverat|Alla optimeringar PÅ|Optimeringar återställda|Script ur laddat|Config lista uppdaterad|Discord länk kopierad!|Sr Red|discord.gg/j3TkJh6uYp|Kopiera Discord Länk|© 2026 Sr Red|Klicka på ett språk för att översätta hela gränssnittet.|Språk inställt på %s|Arsenal laddat framgångsrikt|Legit|Normal|Tangent|Spelet stöds inte|Keybind Blockerad|Keybind Används|K reserverad för Minimera|%s är redan bunden till: %s|FOV Ändrare|FOV Värde",
    id = "BETAX|Memuat...|Tempur|Senjata|Gerakan|Visual|Pengaturan|Bahasa|Kredit|BIDIK|HITBOX|TRIGGERBOT|JARAK DEKAT|RECOIL|KECEPATAN TEMBAK|AUTO|KECEPATAN|LOMPAT|ANTI-AFK|ESP|MODUL ESP|LINGKUNGAN|BUAT CONFIG|CONFIG TERSIMPAN|OPTIMASI|ZONA BAHAYA|PENDIRI & DEV|KOMUNITAS|VERSI|BAHASA|Silent Headshot|Silent FOV|Aimbot|Mode Aimbot|Aimbot FOV|Wall Check|Head Expander|Ukuran Kepala|Backstab|Triggerbot|Jeda Trigger|Tanpa Recoil|Rapid Fire|Reload Cepat|Insta Reload|Auto Shoot|Auto Shoot FOV|Kecepatan|Nilai Kecepatan|Lompat Tak Terbatas|Anti-AFK|ESP Pemain|ESP Kotak|ESP Nama|ESP Jarak|ESP Kesehatan|ESP Tracer|ESP Titik Kepala|Jarak Maks|Grafik Rendah|Tanpa Bayangan|Tanpa Kabut|Tanpa Partikel|Nama config + Enter untuk simpan...|Belum ada config tersimpan.|Muat|Segarkan Daftar|Nonaktifkan Autoload|Boost FPS Maks|Reset Optimasi|Unload Script|Tersimpan: %s|Dimuat: %s|Kesalahan|Gagal menyimpan|Config tidak ditemukan|Rusak|Dihapus: %s|Autoload diatur: %s|Autoload dinonaktifkan|Semua optimasi ON|Optimasi direset|Script di-unload|Daftar config diperbarui|Link Discord disalin!|Sr Red|discord.gg/j3TkJh6uYp|Salin Link Discord|© 2026 Sr Red|Klik bahasa untuk menerjemahkan seluruh antarmuka.|Bahasa diatur ke %s|Arsenal berhasil dimuat|Legit|Normal|Tombol|Game tidak didukung|Keybind Diblokir|Keybind Digunakan|K dicadangkan untuk Minimize|%s sudah terikat ke: %s|Pengubah FOV|Nilai FOV",
    vi = "BETAX|Đang tải...|Chiến đấu|Vũ khí|Di chuyển|Hình ảnh|Cài đặt|Ngôn ngữ|Ghi công|NGẮM|HITBOX|TRIGGERBOT|CẬN CHIẾN|GIẬT|TỐC ĐỘ BẮN|TỰ ĐỘNG|TỐC ĐỘ|NHẢY|CHỐNG AFK|ESP|MÔ-ĐUN ESP|MÔI TRƯỜNG|TẠO CONFIG|CONFIG ĐÃ LƯU|TỐI ƯU|VÙNG NGUY HIỂM|NHÀ PHÁT TRIỂN|CỘNG ĐỒNG|PHIÊN BẢN|NGÔN NGỮ|Silent Headshot|Silent FOV|Aimbot|Chế độ Aimbot|Aimbot FOV|Wall Check|Head Expander|Kích thước đầu|Backstab|Triggerbot|Độ trễ Trigger|Không giật|Rapid Fire|Nạp nhanh|Nạp tức thì|Auto Shoot|Auto Shoot FOV|Tốc độ|Giá trị tốc độ|Nhảy vô hạn|Chống AFK|ESP người chơi|ESP khung|ESP tên|ESP khoảng cách|ESP máu|ESP tracer|ESP điểm đầu|Khoảng cách tối đa|Đồ họa thấp|Không bóng|Không sương mù|Không hạt|Tên config + Enter để lưu...|Chưa có config nào.|Tải|Làm mới danh sách|Tắt Autoload|Tăng FPS tối đa|Đặt lại tối ưu|Gỡ script|Đã lưu: %s|Đã tải: %s|Lỗi|Lưu thất bại|Không tìm thấy config|Bị hỏng|Đã xóa: %s|Autoload đã đặt: %s|Autoload đã tắt|Tất cả tối ưu BẬT|Đã đặt lại tối ưu|Script đã gỡ|Danh sách config đã cập nhật|Đã sao chép link Discord!|Sr Red|discord.gg/j3TkJh6uYp|Sao chép Link Discord|© 2026 Sr Red|Nhấn vào ngôn ngữ để dịch toàn bộ giao diện.|Đã đặt ngôn ngữ: %s|Arsenal đã tải thành công|Legit|Normal|Phím|Game không được hỗ trợ|Keybind bị chặn|Keybind đang dùng|K dành cho thu nhỏ|%s đã gán cho: %s|Đổi FOV|Giá trị FOV",
    th = "BETAX|กำลังโหลด...|การต่อสู้|อาวุธ|การเคลื่อนที่|ภาพ|การตั้งค่า|ภาษา|เครดิต|เล็ง|HITBOX|TRIGGERBOT|ระยะประชิด|แรงถีบ|อัตราการยิง|ออโต้|ความเร็ว|กระโดด|ANTI-AFK|ESP|โมดูล ESP|สภาพแวดล้อม|สร้าง CONFIG|CONFIG ที่บันทึก|การปรับแต่ง|โซนอันตราย|ผู้พัฒนา|ชุมชน|เวอร์ชัน|ภาษา|Silent Headshot|Silent FOV|Aimbot|โหมด Aimbot|Aimbot FOV|Wall Check|Head Expander|ขนาดหัว|Backstab|Triggerbot|ดีเลย์ Trigger|ไม่มีแรงถีบ|Rapid Fire|รีโหลดเร็ว|รีโหลดทันที|Auto Shoot|Auto Shoot FOV|ความเร็ว|ค่าความเร็ว|กระโดดไม่จำกัด|ANTI-AFK|ESP ผู้เล่น|ESP กล่อง|ESP ชื่อ|ESP ระยะ|ESP เลือด|ESP เส้น|ESP จุดหัว|ระยะสูงสุด|กราฟิกต่ำ|ไม่มีเงา|ไม่มีหมอก|ไม่มีอนุภาค|ชื่อ config + Enter เพื่อบันทึก...|ยังไม่มี config ที่บันทึก|โหลด|รีเฟรชรายการ|ปิด Autoload|เพิ่ม FPS สูงสุด|รีเซ็ตการปรับแต่ง|ยกเลิกสคริปต์|บันทึก: %s|โหลด: %s|ข้อผิดพลาด|บันทึกไม่สำเร็จ|ไม่พบ config|เสียหาย|ลบ: %s|ตั้ง Autoload: %s|ปิด Autoload|ปรับแต่งทั้งหมดเปิด|รีเซ็ตการปรับแต่ง|ยกเลิกสคริปต์แล้ว|อัปเดตรายการ config|คัดลอกลิงก์ Discord แล้ว!|Sr Red|discord.gg/j3TkJh6uYp|คัดลอกลิงก์ Discord|© 2026 Sr Red|คลิกภาษาเพื่อแปลอินเทอร์เฟซทั้งหมด|ตั้งภาษาเป็น %s|โหลด Arsenal สำเร็จ|Legit|Normal|ปุ่ม|เกมไม่รองรับ|Keybind ถูกบล็อก|Keybind ถูกใช้|K สำหรับย่อ|%s ถูกผูกกับ: %s|เปลี่ยน FOV|ค่า FOV",
    ar = "BETAX|جار التحميل...|قتال|سلاح|حركة|مرئيات|إعدادات|لغة|شكر|تصويب|HITBOX|TRIGGERBOT|قتال قريب|ارتداد|معدل النار|تلقائي|سرعة|قفز|مكافحة AFK|ESP|وحدات ESP|بيئة|إنشاء CONFIG|CONFIGS المحفوظة|تحسينات|منطقة خطر|المطور|المجتمع|الإصدار|اللغات|Silent Headshot|Silent FOV|Aimbot|وضع Aimbot|Aimbot FOV|Wall Check|Head Expander|حجم الرأس|Backstab|Triggerbot|تأخير Trigger|بدون ارتداد|Rapid Fire|إعادة تحميل سريعة|إعادة تحميل فورية|Auto Shoot|Auto Shoot FOV|السرعة|قيمة السرعة|قفز لا نهائي|مكافحة AFK|ESP اللاعب|ESP صندوق|ESP اسم|ESP مسافة|ESP صحة|ESP خط|ESP نقطة الرأس|أقصى مسافة|رسومات منخفضة|بدون ظلال|بدون ضباب|بدون جزيئات|اسم config + Enter للحفظ...|لا توجد configs محفوظة.|تحميل|تحديث القائمة|تعطيل Autoload|أقصى تعزيز FPS|إعادة تحسينات|إلغاء تحميل السكريبت|تم الحفظ: %s|تم التحميل: %s|خطأ|فشل الحفظ|config غير موجود|تالف|تم الحذف: %s|تم تعيين Autoload: %s|تم تعطيل Autoload|كل التحسينات مفعلة|تم إعادة التحسينات|تم إلغاء تحميل السكريبت|تم تحديث قائمة config|تم نسخ رابط Discord!|Sr Red|discord.gg/j3TkJh6uYp|نسخ رابط Discord|© 2026 Sr Red|انقر على لغة لترجمة الواجهة بالكامل.|تم تعيين اللغة إلى %s|تم تحميل Arsenal بنجاح|Legit|Normal|مفتاح|اللعبة غير مدعومة|Keybind محظور|Keybind مستخدم|K مخصصة للتصغير|%s مرتبط بالفعل بـ: %s|تغيير FOV|قيمة FOV",
    hi = "BETAX|लोड हो रहा है...|लड़ाई|हथियार|गति|दृश्य|सेटिंग्स|भाषा|क्रेडिट|निशाना|HITBOX|TRIGGERBOT|मेली|रिकॉइल|फायर रेट|ऑटो|गति|कूद|ANTI-AFK|ESP|ESP मॉड्यूल|वातावरण|CONFIG बनाएं|सेव किए CONFIG|अनुकूलन|खतरा क्षेत्र|डेवलपर|समुदाय|संस्करण|भाषाएं|Silent Headshot|Silent FOV|Aimbot|Aimbot मोड|Aimbot FOV|Wall Check|Head Expander|सिर का आकार|Backstab|Triggerbot|Trigger देरी|बिना रिकॉइल|Rapid Fire|तेज़ रीलोड|तुरंत रीलोड|Auto Shoot|Auto Shoot FOV|गति|गति मान|अनंत कूद|ANTI-AFK|खिलाड़ी ESP|ESP बॉक्स|ESP नाम|ESP दूरी|ESP हेल्थ|ESP ट्रेसर|ESP हेड डॉट|अधिकतम दूरी|कम ग्राफिक्स|बिना छाया|बिना कोहरा|बिना कण|Config नाम + Enter से सेव करें...|अभी कोई config सेव नहीं है।|लोड करें|सूची रीफ्रेश करें|Autoload बंद करें|अधिकतम FPS बूस्ट|अनुकूलन रीसेट करें|स्क्रिप्ट अनलोड करें|सेव हुआ: %s|लोड हुआ: %s|त्रुटि|सेव विफल|Config नहीं मिला|क्षतिग्रस्त|हटाया गया: %s|Autoload सेट: %s|Autoload बंद|सभी अनुकूलन ON|अनुकूलन रीसेट|स्क्रिप्ट अनलोड हुआ|Config सूची अपडेट हुई|Discord लिंक कॉपी हुआ!|Sr Red|discord.gg/j3TkJh6uYp|Discord लिंक कॉपी करें|© 2026 Sr Red|पूरे इंटरफ़ेस को अनुवाद करने के लिए भाषा पर क्लिक करें।|भाषा %s पर सेट हुई|Arsenal सफलतापूर्वक लोड हुआ|Legit|Normal|कुंजी|असमर्थित गेम|Keybind अवरुद्ध|Keybind उपयोग में|K न्यूनतम करने के लिए आरक्षित|%s पहले से बंधा है: %s|FOV बदलें|FOV मान",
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

local GLOW_ASSET = "rbxassetid://1316045217"

local function corner(parent, radius)
    local c = Instance.new("UICorner", parent)
    c.CornerRadius = UDim.new(0, radius)
    return c
end

local function addStroke(parent, color, thickness, transparency, gradColors, gradRot)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    if gradColors then
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(gradColors[1], gradColors[2])
        g.Rotation = gradRot or 0
        g.Parent = s
    end
    s.Parent = parent
    return s
end

local function addGradient(parent, c1, c2, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rotation or 0
    g.Parent = parent
    return g
end

local function addGlow(parent, color, transparency, size, position, zIndex)
    local g = Instance.new("ImageLabel")
    g.Name = "Glow"
    g.BackgroundTransparency = 1
    g.Image = GLOW_ASSET
    g.ImageColor3 = color or Theme.Primary
    g.ImageTransparency = transparency or 0.72
    g.Size = size or UDim2.new(1, 28, 1, 28)
    g.Position = position or UDim2.new(0, -14, 0, -14)
    g.ZIndex = zIndex or 1
    g.Parent = parent
    return g
end

local function addTopHighlight(parent, radius)
    local hl = Instance.new("Frame")
    hl.Size = UDim2.new(1, -4, 0, 1)
    hl.Position = UDim2.new(0, 2, 0, 1)
    hl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hl.BackgroundTransparency = 0.9
    hl.BorderSizePixel = 0
    hl.ZIndex = parent.ZIndex + 1
    hl.Parent = parent
    return hl
end

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_MAP = {}
for i = 1, #B64_CHARS do
    B64_MAP[B64_CHARS:sub(i, i)] = i - 1
end

local function base64Decode(str)
    str = str:gsub("[^%w%+%/=]", "")
    local out = {}
    local i = 1
    local len = #str
    while i <= len do
        local c1 = str:sub(i, i)
        local c2 = str:sub(i + 1, i + 1)
        local c3 = str:sub(i + 2, i + 2)
        local c4 = str:sub(i + 3, i + 3)
        local v1 = B64_MAP[c1] or 0
        local v2 = B64_MAP[c2] or 0
        local v3 = B64_MAP[c3]
        local v4 = B64_MAP[c4]
        local n = (v1 * 262144) + (v2 * 4096)
        if v3 then n = n + (v3 * 64) end
        if v4 then n = n + v4 end
        out[#out + 1] = string.char(math.floor(n / 65536) % 256)
        if v3 then
            out[#out + 1] = string.char(math.floor(n / 256) % 256)
        end
        if v4 then
            out[#out + 1] = string.char(n % 256)
        end
        i = i + 4
    end
    return table.concat(out)
end

local function resolvePID()
    local function extractNumber(v)
        if type(v) == "number" then return tostring(math.floor(v)) end
        if type(v) == "string" then
            local n = v:match("%d+")
            if n then return n end
        end
        return nil
    end

    local envs = {}
    local function addEnv(e)
        if type(e) == "table" then
            for _, existing in ipairs(envs) do
                if existing == e then return end
            end
            table.insert(envs, e)
        end
    end

    if type(getgenv) == "function" then
        local ok, e = pcall(getgenv)
        if ok then addEnv(e) end
    end
    if type(getfenv) == "function" then
        local ok0, e0 = pcall(getfenv, 0)
        if ok0 then addEnv(e0) end
        local ok1, e1 = pcall(getfenv, 1)
        if ok1 then addEnv(e1) end
    end
    addEnv(_G)
    if type(shared) == "table" then addEnv(shared) end

    local directNames = {
        "getpid", "getprocessid", "get_process_id", "get_pid",
        "getpidnumber", "get_pid_number", "GetPID", "PID", "MIST_PID", "EXECUTOR_PID",
    }

    for _, env in ipairs(envs) do
        for _, name in ipairs(directNames) do
            local val = env[name]
            if type(val) == "function" then
                local ok, res = pcall(val)
                if ok then
                    local n = extractNumber(res)
                    if n then return n end
                end
            elseif val ~= nil then
                local n = extractNumber(val)
                if n then return n end
            end
        end
        local nestedNames = {
            "mist", "Mist", "utility", "Utility", "utils", "Utils",
            "debug", "env", "executor", "syn", "fluxus", "delta", "cheat", "process", "file"
        }
        for _, tblName in ipairs(nestedNames) do
            local tbl = env[tblName]
            if type(tbl) == "table" then
                for _, name in ipairs({ "getpid", "get_pid", "get_process_id", "pid", "PID" }) do
                    local val = tbl[name]
                    if type(val) == "function" then
                        local ok, res = pcall(val)
                        if ok then
                            local n = extractNumber(res)
                            if n then return n end
                        end
                    elseif val ~= nil then
                        local n = extractNumber(val)
                        if n then return n end
                    end
                end
            end
        end
    end

    if type(io) == "table" and type(io.popen) == "function" then
        local cmds = {
            'tasklist /FI "IMAGENAME eq RobloxPlayerBeta.exe" /FO CSV /NH',
            'wmic process where "name=\'RobloxPlayerBeta.exe\'" get ProcessId /value',
            'powershell -NoProfile -Command "(Get-Process RobloxPlayerBeta -ErrorAction SilentlyContinue).Id"',
            'pidof RobloxPlayerBeta',
            'pgrep -f RobloxPlayerBeta',
        }
        for _, cmd in ipairs(cmds) do
            local ok, handle = pcall(io.popen, cmd)
            if ok and handle then
                local readOk, out = pcall(function() return handle:read("*a") end)
                pcall(function() handle:close() end)
                if readOk and type(out) == "string" then
                    local pid = out:match('"RobloxPlayerBeta%.exe","(%d+)"')
                        or out:match("ProcessId=(%d+)")
                        or out:match("^%s*(%d+)%s*$")
                        or out:match("(%d+)")
                    if pid then return pid end
                end
            end
        end
    end

    return nil
end

local function resolveLogo()
    if LOGO_ASSET_ID and tonumber(LOGO_ASSET_ID) and tonumber(LOGO_ASSET_ID) > 0 then
        return "rbxassetid://" .. tostring(LOGO_ASSET_ID)
    end

    local hasWrite = type(writefile) == "function"
    local hasAsset = type(getcustomasset) == "function"
    local hasMakeFolder = type(makefolder) == "function"

    local candidates = {
        LOGO_FILE,
        "workspace/" .. LOGO_FILE,
        "BetaX/" .. LOGO_FILE,
        "images/" .. LOGO_FILE,
    }

    if hasWrite and LOGO_B64 ~= "" then
        local pngBytes = base64Decode(LOGO_B64)
        for _, path in ipairs(candidates) do
            local folder = path:match("^(.+)/[^/]+$")
            if folder and hasMakeFolder and type(isfolder) == "function" then
                local okF, exists = pcall(isfolder, folder)
                if okF and not exists then
                    pcall(makefolder, folder)
                end
            end
            pcall(writefile, path, pngBytes)
        end
    end

    if hasAsset then
        local tryPaths = {
            LOGO_FILE,
            "workspace/" .. LOGO_FILE,
            "BetaX/" .. LOGO_FILE,
            "images/" .. LOGO_FILE,
        }
        for _, path in ipairs(tryPaths) do
            local exists = true
            if type(isfile) == "function" then
                local okF, res = pcall(isfile, path)
                exists = okF and res
            end
            if exists then
                local okA, asset = pcall(getcustomasset, path)
                if okA and type(asset) == "string" and asset ~= "" then
                    return asset
                end
            end
        end
    end

    return nil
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

    local color = Theme.Warning
    if typeStr == "error" then color = Theme.Danger
    elseif typeStr == "success" then color = Theme.Emerald
    elseif typeStr == "info" then color = Theme.Ice end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 310, 0, 74)
    frame.Position = UDim2.new(1, 40, 0, 86 + idx * 84)
    frame.BackgroundColor3 = Theme.Surface
    frame.BorderSizePixel = 0
    frame.ZIndex = 999
    frame.Parent = gui
    corner(frame, 10)

    local stroke = addStroke(frame, color, 1.2, 0.35, { color, Theme.Border }, 90)

    local accent = Instance.new("Frame", frame)
    accent.Size = UDim2.new(0, 3, 1, -16)
    accent.Position = UDim2.new(0, 0, 0, 8)
    accent.BackgroundColor3 = color
    accent.BorderSizePixel = 0
    accent.ZIndex = 1001
    corner(accent, 999)

    local iconBadge = Instance.new("Frame", frame)
    iconBadge.Size = UDim2.new(0, 28, 0, 28)
    iconBadge.Position = UDim2.new(0, 12, 0, 12)
    iconBadge.BackgroundColor3 = Theme.Surface2
    iconBadge.BorderSizePixel = 0
    iconBadge.ZIndex = 1001
    corner(iconBadge, 999)
    addStroke(iconBadge, color, 1.2, 0.2)

    local dot = Instance.new("Frame", iconBadge)
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.Position = UDim2.new(0.5, -5, 0.5, -5)
    dot.BackgroundColor3 = color
    dot.BorderSizePixel = 0
    dot.ZIndex = 1002
    corner(dot, 999)

    local t = Instance.new("TextLabel", frame)
    t.Size = UDim2.new(1, -58, 0, 20)
    t.Position = UDim2.new(0, 48, 0, 10)
    t.BackgroundTransparency = 1
    t.Font = Theme.FontBold
    t.TextSize = 13
    t.TextColor3 = Theme.Text
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextTruncate = Enum.TextTruncate.AtEnd
    t.Text = tostring(title)
    t.ZIndex = 1001

    local c = Instance.new("TextLabel", frame)
    c.Size = UDim2.new(1, -58, 0, 28)
    c.Position = UDim2.new(0, 48, 0, 30)
    c.BackgroundTransparency = 1
    c.Font = Theme.Font
    c.TextSize = 11
    c.TextColor3 = Theme.TextDim
    c.TextXAlignment = Enum.TextXAlignment.Left
    c.TextWrapped = true
    c.TextTruncate = Enum.TextTruncate.AtEnd
    c.Text = tostring(content)
    c.ZIndex = 1001

    local progBg = Instance.new("Frame", frame)
    progBg.Size = UDim2.new(1, -24, 0, 2)
    progBg.Position = UDim2.new(0, 12, 1, -6)
    progBg.BackgroundColor3 = Theme.Surface3
    progBg.BorderSizePixel = 0
    progBg.ZIndex = 1001
    corner(progBg, 999)

    local progFill = Instance.new("Frame", progBg)
    progFill.Size = UDim2.new(1, 0, 1, 0)
    progFill.BackgroundColor3 = color
    progFill.BorderSizePixel = 0
    progFill.ZIndex = 1002
    corner(progFill, 999)

    TweenService:Create(progFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 1, 0)
    }):Play()

    table.insert(activeNotifs, frame)

    TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(1, -330, 0, 86 + idx * 84)
    }):Play()

    task.delay(duration, function()
        for i, n in ipairs(activeNotifs) do
            if n == frame then
                table.remove(activeNotifs, i)
                break
            end
        end
        if not frame or not frame.Parent then return end
        TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 40, 0, frame.Position.Y.Offset)
        }):Play()
        task.wait(0.28)
        if frame and frame.Parent then frame:Destroy() end
    end)
end

function UI.notify(title, content, duration, isError)
    if not UI._gui then return end
    pushNotify(UI._gui, title, content, duration, isError and "error" or "info")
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

local function drawTabIcon(holder, nameKey)
    local parts = {}
    local function addPart(obj, isStroke)
        table.insert(parts, { obj = obj, isStroke = isStroke })
        return obj
    end

    if nameKey == "tab_combat" then
        local ring = Instance.new("Frame", holder)
        ring.Size = UDim2.new(0, 13, 0, 13)
        ring.Position = UDim2.new(0.5, -6, 0.5, -6)
        ring.BackgroundTransparency = 1
        corner(ring, 999)
        addPart(addStroke(ring, Theme.Text, 1.5, 0), true)

        local center = Instance.new("Frame", holder)
        center.Size = UDim2.new(0, 3, 0, 3)
        center.Position = UDim2.new(0.5, -1, 0.5, -1)
        center.BackgroundColor3 = Theme.Text
        center.BorderSizePixel = 0
        corner(center, 999)
        addPart(center, false)

        for _, cfg in ipairs({
            { UDim2.new(0.5, -0.5, 0, 0), UDim2.new(0, 1, 0, 4) },
            { UDim2.new(0.5, -0.5, 1, -4), UDim2.new(0, 1, 0, 4) },
            { UDim2.new(0, 0, 0.5, -0.5), UDim2.new(0, 4, 0, 1) },
            { UDim2.new(1, -4, 0.5, -0.5), UDim2.new(0, 4, 0, 1) },
        }) do
            local tick = Instance.new("Frame", holder)
            tick.Position = cfg[1]
            tick.Size = cfg[2]
            tick.BackgroundColor3 = Theme.Text
            tick.BorderSizePixel = 0
            addPart(tick, false)
        end
    elseif nameKey == "tab_weapon" then
        local body = Instance.new("Frame", holder)
        body.Size = UDim2.new(0, 14, 0, 5)
        body.Position = UDim2.new(0.5, -7, 0.5, -3)
        body.BackgroundColor3 = Theme.Text
        body.BorderSizePixel = 0
        corner(body, 2)
        addPart(body, false)

        local barrel = Instance.new("Frame", holder)
        barrel.Size = UDim2.new(0, 5, 0, 2)
        barrel.Position = UDim2.new(0.5, 5, 0.5, -1.5)
        barrel.BackgroundColor3 = Theme.Text
        barrel.BorderSizePixel = 0
        addPart(barrel, false)

        local grip = Instance.new("Frame", holder)
        grip.Size = UDim2.new(0, 3, 0, 6)
        grip.Position = UDim2.new(0.5, -5, 0.5, 1)
        grip.Rotation = 18
        grip.BackgroundColor3 = Theme.Text
        grip.BorderSizePixel = 0
        corner(grip, 1)
        addPart(grip, false)
    elseif nameKey == "tab_movement" then
        local top = Instance.new("Frame", holder)
        top.Size = UDim2.new(0, 10, 0, 2)
        top.Position = UDim2.new(0.5, -6, 0.5, -5)
        top.Rotation = 42
        top.BackgroundColor3 = Theme.Text
        top.BorderSizePixel = 0
        corner(top, 2)
        addPart(top, false)

        local bot = Instance.new("Frame", holder)
        bot.Size = UDim2.new(0, 10, 0, 2)
        bot.Position = UDim2.new(0.5, -6, 0.5, 3)
        bot.Rotation = -42
        bot.BackgroundColor3 = Theme.Text
        bot.BorderSizePixel = 0
        corner(bot, 2)
        addPart(bot, false)
    elseif nameKey == "tab_visuals" then
        local eye = Instance.new("Frame", holder)
        eye.Size = UDim2.new(0, 15, 0, 9)
        eye.Position = UDim2.new(0.5, -7.5, 0.5, -4.5)
        eye.BackgroundTransparency = 1
        corner(eye, 999)
        addPart(addStroke(eye, Theme.Text, 1.5, 0), true)

        local pupil = Instance.new("Frame", holder)
        pupil.Size = UDim2.new(0, 5, 0, 5)
        pupil.Position = UDim2.new(0.5, -2.5, 0.5, -2.5)
        pupil.BackgroundColor3 = Theme.Text
        pupil.BorderSizePixel = 0
        corner(pupil, 999)
        addPart(pupil, false)
    elseif nameKey == "tab_language" then
        local globe = Instance.new("Frame", holder)
        globe.Size = UDim2.new(0, 13, 0, 13)
        globe.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)
        globe.BackgroundTransparency = 1
        corner(globe, 999)
        addPart(addStroke(globe, Theme.Text, 1.4, 0), true)

        local vLine = Instance.new("Frame", holder)
        vLine.Size = UDim2.new(0, 5, 0, 13)
        vLine.Position = UDim2.new(0.5, -2.5, 0.5, -6.5)
        vLine.BackgroundTransparency = 1
        corner(vLine, 999)
        addPart(addStroke(vLine, Theme.Text, 1, 0.2), true)

        local hLine = Instance.new("Frame", holder)
        hLine.Size = UDim2.new(0, 13, 0, 1)
        hLine.Position = UDim2.new(0.5, -6.5, 0.5, -0.5)
        hLine.BackgroundColor3 = Theme.Text
        hLine.BorderSizePixel = 0
        addPart(hLine, false)
    elseif nameKey == "tab_settings" then
        local gear = Instance.new("Frame", holder)
        gear.Size = UDim2.new(0, 10, 0, 10)
        gear.Position = UDim2.new(0.5, -5, 0.5, -5)
        gear.BackgroundTransparency = 1
        corner(gear, 999)
        addPart(addStroke(gear, Theme.Text, 1.6, 0), true)

        local core = Instance.new("Frame", holder)
        core.Size = UDim2.new(0, 3, 0, 3)
        core.Position = UDim2.new(0.5, -1.5, 0.5, -1.5)
        core.BackgroundColor3 = Theme.Text
        core.BorderSizePixel = 0
        corner(core, 999)
        addPart(core, false)

        for _, cfg in ipairs({
            { UDim2.new(0.5, -0.5, 0, 1), UDim2.new(0, 1, 0, 3) },
            { UDim2.new(0.5, -0.5, 1, -4), UDim2.new(0, 1, 0, 3) },
            { UDim2.new(0, 1, 0.5, -0.5), UDim2.new(0, 3, 0, 1) },
            { UDim2.new(1, -4, 0.5, -0.5), UDim2.new(0, 3, 0, 1) },
        }) do
            local tooth = Instance.new("Frame", holder)
            tooth.Position = cfg[1]
            tooth.Size = cfg[2]
            tooth.BackgroundColor3 = Theme.Text
            tooth.BorderSizePixel = 0
            addPart(tooth, false)
        end
    else
        local diamond = Instance.new("Frame", holder)
        diamond.Size = UDim2.new(0, 8, 0, 8)
        diamond.Position = UDim2.new(0.5, -4, 0.5, -4)
        diamond.Rotation = 45
        diamond.BackgroundColor3 = Theme.Text
        diamond.BorderSizePixel = 0
        corner(diamond, 2)
        addPart(diamond, false)
    end

    return parts
end

local function setIconColor(parts, color)
    for _, item in ipairs(parts) do
        if item.isStroke then
            item.obj.Color = color
        else
            item.obj.BackgroundColor3 = color
        end
    end
end

function UI:CreateWindow(opts)
    opts = opts or {}
    self._textUpdaters = {}
    self._languageCallbacks = {}

    local old = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
    if old then old:Destroy() end

    local LocalPlayer = Players.LocalPlayer
    local userId = LocalPlayer.UserId
    local displayName = LocalPlayer.DisplayName
    local userName = LocalPlayer.Name
    local pid = resolvePID()
    local avatarImg = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=60&h=60", userId)

    local gui = Instance.new("ScreenGui")
    gui.Name = "BetaX"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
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
    frame.Size = UDim2.new(0, 660, 0, 486)
    frame.Position = UDim2.new(0.5, -330, 0.5, -243)
    frame.BackgroundColor3 = Theme.Bg
    frame.BorderSizePixel = 0
    frame.ClipsDescendants = true
    frame.ZIndex = 2
    corner(frame, 14)
    Window.frame = frame

    local bgGrad = addGradient(frame, Color3.fromRGB(12, 16, 25), Color3.fromRGB(6, 9, 14), 90)

    local frameStroke = addStroke(frame, Theme.Border, 1.2, 0.25, { Theme.Primary, Theme.Ice }, 45)

    -- Ambient background glow layer (behind UI)
    local ambient = Instance.new("Frame", frame)
    ambient.Name = "Ambient"
    ambient.Size = UDim2.new(1, 0, 1, 0)
    ambient.BackgroundTransparency = 1
    ambient.ZIndex = 0
    ambient.Active = false

    local glowTL = Instance.new("ImageLabel", ambient)
    glowTL.BackgroundTransparency = 1
    glowTL.Image = GLOW_ASSET
    glowTL.ImageColor3 = Theme.Primary
    glowTL.ImageTransparency = 0.84
    glowTL.Size = UDim2.new(0, 240, 0, 240)
    glowTL.Position = UDim2.new(0, -90, 0, -90)
    glowTL.ZIndex = 0

    local glowBR = Instance.new("ImageLabel", ambient)
    glowBR.BackgroundTransparency = 1
    glowBR.Image = GLOW_ASSET
    glowBR.ImageColor3 = Theme.Ice
    glowBR.ImageTransparency = 0.88
    glowBR.Size = UDim2.new(0, 260, 0, 260)
    glowBR.Position = UDim2.new(1, -170, 1, -170)
    glowBR.ZIndex = 0

    local snowLayer = Instance.new("Frame", ambient)
    snowLayer.Size = UDim2.new(1, 0, 1, 0)
    snowLayer.BackgroundTransparency = 1
    snowLayer.ZIndex = 0
    snowLayer.Active = false

    local snow = {}
    do
        local rng = Random.new()
        for _ = 1, 16 do
            local s = Instance.new("Frame")
            local sz = rng:NextNumber(2, 3)
            s.Size = UDim2.new(0, sz, 0, sz)
            s.BackgroundColor3 = Theme.Snow
            s.BackgroundTransparency = rng:NextNumber(0.72, 0.9)
            s.BorderSizePixel = 0
            s.ZIndex = 0
            corner(s, 999)
            s.Parent = snowLayer
            local x = rng:NextNumber(0, 1)
            local y = rng:NextNumber(0, 1)
            s.Position = UDim2.new(x, 0, y, 0)
            table.insert(snow, {
                frame = s,
                x = x,
                y = y,
                speed = rng:NextNumber(8, 20),
                sway = rng:NextNumber(0.1, 0.4),
                phase = rng:NextNumber(0, 6.28),
            })
        end
    end

    -- Header
    local header = Instance.new("Frame", frame)
    header.Size = UDim2.new(1, 0, 0, 68)
    header.BackgroundColor3 = Theme.Surface
    header.BackgroundTransparency = 0.06
    header.BorderSizePixel = 0
    header.Active = true
    header.ZIndex = 5
    corner(header, 14)

    local headerFix = Instance.new("Frame", header)
    headerFix.Size = UDim2.new(1, 0, 0, 14)
    headerFix.Position = UDim2.new(0, 0, 1, -14)
    headerFix.BackgroundColor3 = Theme.Surface
    headerFix.BackgroundTransparency = 0.06
    headerFix.BorderSizePixel = 0
    headerFix.ZIndex = 5

    local headerGrad = addGradient(header, Color3.fromRGB(22, 28, 40), Color3.fromRGB(12, 16, 24), 90)

    local headerLine = Instance.new("Frame", header)
    headerLine.Size = UDim2.new(1, -24, 0, 1)
    headerLine.Position = UDim2.new(0, 12, 1, -1)
    headerLine.BackgroundColor3 = Theme.BorderLight
    headerLine.BackgroundTransparency = 0.35
    headerLine.BorderSizePixel = 0
    headerLine.ZIndex = 6
    addGradient(headerLine, Theme.Primary, Theme.Ice, 0)

    -- Drag area (excludes profile & minimize)
    local dragArea = Instance.new("Frame", header)
    dragArea.Size = UDim2.new(1, -400, 1, 0)
    dragArea.Position = UDim2.new(0, 0, 0, 0)
    dragArea.BackgroundTransparency = 1
    dragArea.Active = true
    dragArea.ZIndex = 6

    -- Logo
    local logoHolder = Instance.new("Frame", header)
    logoHolder.Size = UDim2.new(0, 44, 0, 44)
    logoHolder.Position = UDim2.new(0, 14, 0, 12)
    logoHolder.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
    logoHolder.BorderSizePixel = 0
    logoHolder.ZIndex = 7
    corner(logoHolder, 999)
    addStroke(logoHolder, Theme.Primary, 1.8, 0, { Theme.Primary, Theme.Gold }, 45)
    addGlow(logoHolder, Theme.Primary, 0.72, UDim2.new(1, 18, 1, 18), UDim2.new(0, -9, 0, -9), 6)

    local logoImgResolved = resolveLogo()
    if logoImgResolved then
        local img = Instance.new("ImageLabel", logoHolder)
        img.Size = UDim2.new(1, -4, 1, -4)
        img.Position = UDim2.new(0, 2, 0, 2)
        img.BackgroundTransparency = 1
        img.Image = logoImgResolved
        img.ScaleType = Enum.ScaleType.Fit
        img.ZIndex = 8
        pcall(function() img.ResampleMode = Enum.ResamplerMode.Default end)
        corner(img, 999)
    else
        local bx = Instance.new("TextLabel", logoHolder)
        bx.Size = UDim2.new(1, 0, 1, 0)
        bx.BackgroundTransparency = 1
        bx.Font = Theme.FontExtra
        bx.TextSize = 17
        bx.TextColor3 = Theme.Snow
        bx.Text = "BX"
        bx.ZIndex = 8
        local hat = Instance.new("Frame", logoHolder)
        hat.Size = UDim2.new(0, 20, 0, 8)
        hat.Position = UDim2.new(0, 20, 0, 1)
        hat.BackgroundColor3 = Theme.Primary
        hat.BorderSizePixel = 0
        hat.Rotation = -18
        hat.ZIndex = 9
        corner(hat, 4)
        local trim = Instance.new("Frame", hat)
        trim.Size = UDim2.new(1, 0, 0, 3)
        trim.Position = UDim2.new(0, 0, 1, -3)
        trim.BackgroundColor3 = Theme.Snow
        trim.BorderSizePixel = 0
        trim.ZIndex = 9
        corner(trim, 2)
        local pom = Instance.new("Frame", logoHolder)
        pom.Size = UDim2.new(0, 6, 0, 6)
        pom.Position = UDim2.new(0, 36, 0, 0)
        pom.BackgroundColor3 = Theme.Snow
        pom.BorderSizePixel = 0
        pom.ZIndex = 9
        corner(pom, 999)
    end

    -- Brand title
    local title = Instance.new("TextLabel", header)
    title.Size = UDim2.new(0, 90, 0, 22)
    title.Position = UDim2.new(0, 68, 0, 9)
    title.BackgroundTransparency = 1
    title.Font = Theme.FontExtra
    title.TextColor3 = Theme.Text
    title.TextSize = 17
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 7
    addGradient(title, Theme.Snow, Theme.Ice, 0)
    UI:registerUpdater(function() title.Text = UI.tr("window_title") end)
    title.Text = UI.tr("window_title")

    local xmasBadge = Instance.new("TextLabel", header)
    xmasBadge.Size = UDim2.new(0, 46, 0, 17)
    xmasBadge.Position = UDim2.new(0, 146, 0, 12)
    xmasBadge.BackgroundColor3 = Theme.Primary
    xmasBadge.BorderSizePixel = 0
    xmasBadge.Font = Theme.FontExtra
    xmasBadge.TextSize = 9
    xmasBadge.TextColor3 = Theme.Snow
    xmasBadge.Text = "XMAS"
    xmasBadge.ZIndex = 8
    corner(xmasBadge, 5)
    addGradient(xmasBadge, Theme.Primary, Theme.Gold2, 0)
    addGlow(xmasBadge, Theme.Primary, 0.78, UDim2.new(1, 10, 1, 10), UDim2.new(0, -5, 0, -5), 7)

    local sub = Instance.new("TextLabel", header)
    sub.Size = UDim2.new(0, 240, 0, 16)
    sub.Position = UDim2.new(0, 68, 0, 34)
    sub.BackgroundTransparency = 1
    sub.Font = Theme.FontBold
    sub.Text = UI.tr("loading")
    sub.TextColor3 = Theme.TextDim
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.ZIndex = 7
    Window.subtitle = sub
    Window.subtitleKey = "loading"

    UI:registerUpdater(function()
        if Window.subtitleKey then sub.Text = UI.tr(Window.subtitleKey) end
    end)

    -- Profile Card
    local profileCard = Instance.new("Frame", header)
    profileCard.Size = UDim2.new(0, 226, 0, 48)
    profileCard.Position = UDim2.new(1, -272, 0, 10)
    profileCard.BackgroundColor3 = Theme.Surface2
    profileCard.BackgroundTransparency = 0.25
    profileCard.BorderSizePixel = 0
    profileCard.ZIndex = 7
    corner(profileCard, 12)
    addStroke(profileCard, Theme.Border, 1, 0.2)

    local avatarHolder = Instance.new("Frame", profileCard)
    avatarHolder.Size = UDim2.new(0, 36, 0, 36)
    avatarHolder.Position = UDim2.new(0, 6, 0, 6)
    avatarHolder.BackgroundColor3 = Theme.Surface3
    avatarHolder.BorderSizePixel = 0
    avatarHolder.ZIndex = 8
    corner(avatarHolder, 999)
    addStroke(avatarHolder, Theme.Gold, 1.6, 0, { Theme.Gold, Theme.Primary }, 45)

    local avatar = Instance.new("ImageLabel", avatarHolder)
    avatar.Size = UDim2.new(1, -4, 1, -4)
    avatar.Position = UDim2.new(0, 2, 0, 2)
    avatar.BackgroundTransparency = 1
    avatar.Image = avatarImg
    avatar.ZIndex = 9
    corner(avatar, 999)

    local onlineDot = Instance.new("Frame", avatarHolder)
    onlineDot.Size = UDim2.new(0, 9, 0, 9)
    onlineDot.Position = UDim2.new(1, -9, 1, -9)
    onlineDot.BackgroundColor3 = Theme.Emerald
    onlineDot.BorderSizePixel = 0
    onlineDot.ZIndex = 10
    corner(onlineDot, 999)
    addStroke(onlineDot, Theme.BgDeep, 1.5, 0)

    local nameLbl = Instance.new("TextLabel", profileCard)
    nameLbl.Size = UDim2.new(0, 110, 0, 15)
    nameLbl.Position = UDim2.new(0, 48, 0, 6)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Font = Theme.FontBold
    nameLbl.TextSize = 12
    nameLbl.TextColor3 = Theme.Text
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.Text = displayName
    nameLbl.ZIndex = 8

    local userLbl = Instance.new("TextLabel", profileCard)
    userLbl.Size = UDim2.new(0, 110, 0, 12)
    userLbl.Position = UDim2.new(0, 48, 0, 21)
    userLbl.BackgroundTransparency = 1
    userLbl.Font = Theme.Font
    userLbl.TextSize = 9
    userLbl.TextColor3 = Theme.TextDim
    userLbl.TextXAlignment = Enum.TextXAlignment.Left
    userLbl.TextTruncate = Enum.TextTruncate.AtEnd
    userLbl.Text = "@" .. userName
    userLbl.ZIndex = 8

    local pidPill = Instance.new("Frame", profileCard)
    pidPill.Size = UDim2.new(0, 58, 0, 15)
    pidPill.Position = UDim2.new(1, -63, 0, 7)
    pidPill.BackgroundColor3 = Theme.Surface
    pidPill.BorderSizePixel = 0
    pidPill.ZIndex = 8
    corner(pidPill, 5)
    addStroke(pidPill, pid and Theme.Emerald or Theme.Border, 1, 0.2)

    local pidLbl = Instance.new("TextLabel", pidPill)
    pidLbl.Size = UDim2.new(1, 0, 1, 0)
    pidLbl.BackgroundTransparency = 1
    pidLbl.Font = Theme.FontExtra
    pidLbl.TextSize = 8
    pidLbl.TextColor3 = pid and Theme.Emerald or Theme.TextMuted
    pidLbl.Text = pid and ("PID " .. tostring(pid)) or "PID ---"
    pidLbl.ZIndex = 9

    -- Minimize button
    local minBtn = Instance.new("TextButton", header)
    minBtn.Size = UDim2.new(0, 32, 0, 32)
    minBtn.Position = UDim2.new(1, -40, 0.5, -16)
    minBtn.BackgroundColor3 = Theme.Surface2
    minBtn.Text = "-"
    minBtn.Font = Theme.FontExtra
    minBtn.TextSize = 18
    minBtn.TextColor3 = Theme.TextDim
    minBtn.AutoButtonColor = false
    minBtn.ZIndex = 8
    corner(minBtn, 8)

    local minGlow = addGlow(minBtn, Theme.Primary, 0.9, UDim2.new(1, 10, 1, 10), UDim2.new(0, -5, 0, -5), 7)

    -- Sidebar
    local sidebar = Instance.new("Frame", frame)
    sidebar.Size = UDim2.new(0, 148, 1, -82)
    sidebar.Position = UDim2.new(0, 12, 0, 74)
    sidebar.BackgroundColor3 = Theme.Surface
    sidebar.BackgroundTransparency = 0.12
    sidebar.BorderSizePixel = 0
    sidebar.ZIndex = 4
    corner(sidebar, 12)
    addStroke(sidebar, Theme.Border, 1, 0.35)
    addTopHighlight(sidebar)

    local sideLayout = Instance.new("UIListLayout", sidebar)
    sideLayout.FillDirection = Enum.FillDirection.Vertical
    sideLayout.Padding = UDim.new(0, 6)
    sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    sideLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local sidePad = Instance.new("UIPadding", sidebar)
    sidePad.PaddingTop = UDim.new(0, 8)
    sidePad.PaddingBottom = UDim.new(0, 8)

    -- Content holder
    local content = Instance.new("Frame", frame)
    content.Size = UDim2.new(1, -172, 1, -82)
    content.Position = UDim2.new(0, 160, 0, 74)
    content.BackgroundTransparency = 1
    content.ZIndex = 4

    function Window:setSubtitle(text)
        self.subtitleKey = nil
        if self.subtitle then self.subtitle.Text = text end
    end

    function Window:setMinimized(v)
        self.minimized = v
        sidebar.Visible = not v
        content.Visible = not v
        frame.Size = v and UDim2.new(0, 660, 0, 68) or UDim2.new(0, 660, 0, 486)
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

    -- Drag & hover
    dragArea.InputBegan:Connect(function(input)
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

    minBtn.MouseEnter:Connect(function()
        TweenService:Create(minBtn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Primary, TextColor3 = Theme.Snow }):Play()
        TweenService:Create(minGlow, TweenInfo.new(0.15), { ImageTransparency = 0.55 }):Play()
    end)
    minBtn.MouseLeave:Connect(function()
        TweenService:Create(minBtn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Surface2, TextColor3 = Theme.TextDim }):Play()
        TweenService:Create(minGlow, TweenInfo.new(0.15), { ImageTransparency = 0.9 }):Play()
    end)

    table.insert(Window.connections, UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Window.toggleKey then
            if UserInputService:GetFocusedTextBox() then return end
            local recording = false
            for _, h in pairs(Window.handles) do
                if h.keyBtn and h.keyBtn.Text == "..." then
                    recording = true
                    break
                end
            end
            if recording then return end
            Window:setMinimized(not Window.minimized)
        end
    end))

    table.insert(Window.connections, RunService.RenderStepped:Connect(function(dt)
        if #snow == 0 then return end
        local h = frame.AbsoluteSize.Y
        if h <= 0 then return end
        local t = tick()
        for _, sf in ipairs(snow) do
            sf.y = sf.y + (sf.speed * dt) / h
            if sf.y > 1.02 then
                sf.y = -0.02
                sf.x = math.random()
            end
            local swayX = sf.x + math.sin(t * 1.2 + sf.phase) * 0.004 * sf.sway
            sf.frame.Position = UDim2.new(swayX, 0, sf.y, 0)
        end
    end))

    minBtn.MouseButton1Click:Connect(function() Window:setMinimized(not Window.minimized) end)

    function Window:CreateTab(nameKey, icon)
        local tab = {
            nameKey = nameKey,
            window = self,
        }
        local btn = Instance.new("TextButton", sidebar)
        btn.Size = UDim2.new(1, -14, 0, 40)
        btn.BackgroundColor3 = Theme.Surface2
        btn.BackgroundTransparency = 0.65
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 5
        corner(btn, 9)

        local btnGlow = addGlow(btn, Theme.Primary, 0.94, UDim2.new(1, 16, 1, 16), UDim2.new(0, -8, 0, -8), 4)

        local activeBar = Instance.new("Frame", btn)
        activeBar.Size = UDim2.new(0, 3, 0, 18)
        activeBar.Position = UDim2.new(0, 0, 0.5, -9)
        activeBar.BackgroundColor3 = Theme.Primary
        activeBar.BorderSizePixel = 0
        activeBar.ZIndex = 7
        corner(activeBar, 999)
        activeBar.Visible = false

        local iconHolder = Instance.new("Frame", btn)
        iconHolder.Size = UDim2.new(0, 20, 0, 20)
        iconHolder.Position = UDim2.new(0, 10, 0.5, -10)
        iconHolder.BackgroundTransparency = 1
        iconHolder.ZIndex = 6
        local iconParts = drawTabIcon(iconHolder, nameKey)

        local lbl = Instance.new("TextLabel", btn)
        lbl.Size = UDim2.new(1, -40, 1, 0)
        lbl.Position = UDim2.new(0, 36, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Theme.FontBold
        lbl.TextSize = 12
        lbl.TextColor3 = Theme.TextDim
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 6

        UI:registerUpdater(function()
            lbl.Text = UI.tr(nameKey)
        end)
        lbl.Text = UI.tr(nameKey)
        setIconColor(iconParts, Theme.TextDim)

        local container = Instance.new("ScrollingFrame", content)
        container.Size = UDim2.new(1, 0, 1, 0)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.CanvasSize = UDim2.new(0, 0, 0, 0)
        container.AutomaticCanvasSize = Enum.AutomaticSize.Y
        container.ScrollBarThickness = 3
        container.ScrollBarImageColor3 = Theme.Primary
        container.ScrollBarImageTransparency = 0.5
        container.Visible = false
        container.ZIndex = 5

        local layout = Instance.new("UIListLayout", container)
        layout.FillDirection = Enum.FillDirection.Vertical
        layout.Padding = UDim.new(0, 8)
        layout.SortOrder = Enum.SortOrder.LayoutOrder

        local pad = Instance.new("UIPadding", container)
        pad.PaddingTop = UDim.new(0, 2)
        pad.PaddingBottom = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 6)

        local orderCounter = 0
        local function assignOrder(child)
            if child:IsA("GuiObject") and child.LayoutOrder == 0 then
                orderCounter = orderCounter + 10
                child.LayoutOrder = orderCounter
            end
        end
        for _, existing in ipairs(container:GetChildren()) do
            if existing:IsA("GuiObject") then assignOrder(existing) end
        end
        table.insert(self.connections, container.ChildAdded:Connect(function(child)
            if child:IsA("GuiObject") then
                if child.LayoutOrder == 0 then
                    assignOrder(child)
                else
                    if child.LayoutOrder > orderCounter then
                        orderCounter = child.LayoutOrder
                    end
                end
            end
        end))

        tab.btn = btn
        tab.container = container

        local function activate()
            for _, t in ipairs(self.tabs) do
                t.container.Visible = false
                t.btn.BackgroundColor3 = Theme.Surface2
                t.btn.BackgroundTransparency = 0.65
                t.lbl.TextColor3 = Theme.TextDim
                t.activeBar.Visible = false
                setIconColor(t.iconParts, Theme.TextDim)
                TweenService:Create(t.btnGlow, TweenInfo.new(0.18), { ImageTransparency = 0.94 }):Play()
            end
            container.Visible = true
            btn.BackgroundColor3 = Theme.Primary
            btn.BackgroundTransparency = 0.82
            lbl.TextColor3 = Theme.Snow
            activeBar.Visible = true
            setIconColor(iconParts, Theme.Snow)
            TweenService:Create(btnGlow, TweenInfo.new(0.18), { ImageTransparency = 0.62 }):Play()
        end

        tab.lbl = lbl
        tab.activeBar = activeBar
        tab.iconParts = iconParts
        tab.btnGlow = btnGlow

        btn.MouseEnter:Connect(function()
            if container.Visible then return end
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.45 }):Play()
            TweenService:Create(btnGlow, TweenInfo.new(0.15), { ImageTransparency = 0.82 }):Play()
        end)
        btn.MouseLeave:Connect(function()
            if container.Visible then return end
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.65 }):Play()
            TweenService:Create(btnGlow, TweenInfo.new(0.15), { ImageTransparency = 0.94 }):Play()
        end)

        btn.MouseButton1Click:Connect(activate)
        table.insert(self.tabs, tab)
        if #self.tabs == 1 then activate() end

        function tab:CreateSection(titleKey)
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -4, 0, 26)
            holder.BackgroundTransparency = 1

            local bar = Instance.new("Frame", holder)
            bar.Size = UDim2.new(0, 3, 0, 13)
            bar.Position = UDim2.new(0, 0, 0.5, -6.5)
            bar.BackgroundColor3 = Theme.Primary
            bar.BorderSizePixel = 0
            corner(bar, 999)
            addGradient(bar, Theme.Primary, Theme.Gold, 90)

            local lbl = Instance.new("TextLabel", holder)
            lbl.Size = UDim2.new(1, -90, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Font = Theme.FontExtra
            lbl.TextSize = 10
            lbl.TextColor3 = Theme.Gold
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            local function getTitle()
                if titleKey == "sec_founder" then return "BETAX TEAM" end
                return UI.tr(titleKey):upper()
            end
            UI:registerUpdater(function() lbl.Text = getTitle() end)
            lbl.Text = getTitle()

            local line = Instance.new("Frame", holder)
            line.Size = UDim2.new(0, 70, 0, 1)
            line.Position = UDim2.new(1, -70, 0.5, 0)
            line.BackgroundColor3 = Theme.BorderLight
            line.BackgroundTransparency = 0.4
            line.BorderSizePixel = 0
            addGradient(line, Theme.BorderLight, Theme.Bg, 0)
            return holder
        end

        function tab:CreateLabel(cfg, color)
            local lbl = Instance.new("TextLabel", container)
            lbl.Size = UDim2.new(1, -4, 0, 20)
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
            local hasDesc = cfg.Description and cfg.Description ~= ""
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -4, 0, hasDesc and 54 or 46)
            holder.BackgroundColor3 = Theme.Surface2
            holder.BackgroundTransparency = 0.25
            holder.BorderSizePixel = 0
            corner(holder, 10)
            addStroke(holder, Theme.Border, 1, 0.4)
            addTopHighlight(holder)

            local iconBox = Instance.new("Frame", holder)
            iconBox.Size = UDim2.new(0, 24, 0, 24)
            iconBox.Position = UDim2.new(0, 10, 0.5, -12)
            iconBox.BackgroundColor3 = Theme.Surface3
            iconBox.BorderSizePixel = 0
            corner(iconBox, 7)

            local iconDot = Instance.new("Frame", iconBox)
            iconDot.Size = UDim2.new(0, 8, 0, 8)
            iconDot.Position = UDim2.new(0.5, -4, 0.5, -4)
            iconDot.BackgroundColor3 = Theme.TextMuted
            iconDot.BorderSizePixel = 0
            corner(iconDot, 999)

            local titleLbl = Instance.new("TextLabel", holder)
            titleLbl.Size = UDim2.new(0.55, 0, 0, hasDesc and 16 or 18)
            titleLbl.Position = UDim2.new(0, 42, 0, hasDesc and 9 or 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Font = Theme.FontBold
            titleLbl.TextSize = 12
            titleLbl.TextColor3 = Theme.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.TextTruncate = Enum.TextTruncate.AtEnd

            local descLbl = nil
            if hasDesc then
                descLbl = Instance.new("TextLabel", holder)
                descLbl.Size = UDim2.new(0.55, 0, 0, 14)
                descLbl.Position = UDim2.new(0, 42, 0, 26)
                descLbl.BackgroundTransparency = 1
                descLbl.Font = Theme.Font
                descLbl.TextSize = 10
                descLbl.TextColor3 = Theme.TextDim
                descLbl.Text = cfg.Description
                descLbl.TextXAlignment = Enum.TextXAlignment.Left
                descLbl.TextTruncate = Enum.TextTruncate.AtEnd
            end

            local keyBtn = Instance.new("TextButton", holder)
            keyBtn.Size = UDim2.new(0, 44, 0, 24)
            keyBtn.Position = UDim2.new(1, -102, 0.5, -12)
            keyBtn.BackgroundColor3 = Theme.Surface3
            keyBtn.BorderSizePixel = 0
            keyBtn.Font = Theme.FontBold
            keyBtn.TextSize = 10
            keyBtn.TextColor3 = Theme.TextDim
            keyBtn.AutoButtonColor = false
            corner(keyBtn, 7)
            addStroke(keyBtn, Theme.Border, 1, 0.35)

            local tglBtn = Instance.new("TextButton", holder)
            tglBtn.Size = UDim2.new(0, 48, 0, 24)
            tglBtn.Position = UDim2.new(1, -52, 0.5, -12)
            tglBtn.BackgroundColor3 = Theme.Surface3
            tglBtn.BorderSizePixel = 0
            tglBtn.Text = ""
            tglBtn.AutoButtonColor = false
            corner(tglBtn, 999)
            addStroke(tglBtn, Theme.Border, 1, 0.25)

            local knob = Instance.new("Frame", tglBtn)
            knob.Size = UDim2.new(0, 18, 0, 18)
            knob.Position = UDim2.new(0, 3, 0.5, -9)
            knob.BackgroundColor3 = Theme.Snow
            knob.BorderSizePixel = 0
            corner(knob, 999)
            addStroke(knob, Color3.fromRGB(0, 0, 0), 1, 0.7)

            local state = cfg.Default and true or false
            local boundKey = cfg.Keybind

            local function applyVisual(tween)
                local trackColor = state and Theme.Emerald or Theme.Surface3
                local knobPos = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
                local dotColor = state and Theme.Emerald or Theme.TextMuted
                if tween then
                    TweenService:Create(tglBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { BackgroundColor3 = trackColor }):Play()
                    TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = knobPos }):Play()
                    TweenService:Create(iconDot, TweenInfo.new(0.18), { BackgroundColor3 = dotColor }):Play()
                else
                    tglBtn.BackgroundColor3 = trackColor
                    knob.Position = knobPos
                    iconDot.BackgroundColor3 = dotColor
                end
            end

            local function updateKeyVisual()
                local txt = boundKey or "—"
                keyBtn.Text = txt
                keyBtn.BackgroundColor3 = boundKey and Theme.Primary or Theme.Surface3
                keyBtn.BackgroundTransparency = boundKey and 0.15 or 0
                keyBtn.TextColor3 = boundKey and Theme.Snow or Theme.TextMuted
            end

            local handle = {
                id = cfg.FeatureId,
                keyBtn = keyBtn,
                toggleBtn = tglBtn,
                GetState = function() return state end,
                SetState = function(v, silent)
                    local nv = v and true or false
                    if state == nv then
                        applyVisual(false)
                        return
                    end
                    state = nv
                    applyVisual(true)
                    if not silent and cfg.Callback then pcall(cfg.Callback, state) end
                end,
                Toggle = function()
                    state = not state
                    applyVisual(true)
                    if cfg.Callback then pcall(cfg.Callback, state) end
                end,
                setKeybind = function(key)
                    boundKey = key
                    updateKeyVisual()
                end,
                Sync = function() applyVisual(false) end,
            }

            applyVisual(false)
            updateKeyVisual()

            UI:registerUpdater(function()
                if cfg.NameKey then
                    titleLbl.Text = UI.tr(cfg.NameKey)
                else
                    titleLbl.Text = cfg.Name or "Toggle"
                end
                updateKeyVisual()
            end)
            if cfg.NameKey then
                titleLbl.Text = UI.tr(cfg.NameKey)
            else
                titleLbl.Text = cfg.Name or "Toggle"
            end

            tglBtn.MouseButton1Click:Connect(function() handle.Toggle() end)
            keyBtn.MouseButton1Click:Connect(function()
                if cfg.OnKeybindClick then cfg.OnKeybindClick(cfg.FeatureId, handle) end
            end)

            holder.MouseEnter:Connect(function()
                TweenService:Create(holder, TweenInfo.new(0.15), { BackgroundTransparency = 0.12 }):Play()
            end)
            holder.MouseLeave:Connect(function()
                TweenService:Create(holder, TweenInfo.new(0.15), { BackgroundTransparency = 0.25 }):Play()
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
            holder.Size = UDim2.new(1, -4, 0, 54)
            holder.BackgroundColor3 = Theme.Surface2
            holder.BackgroundTransparency = 0.25
            holder.BorderSizePixel = 0
            corner(holder, 10)
            addStroke(holder, Theme.Border, 1, 0.4)
            addTopHighlight(holder)

            local titleLbl = Instance.new("TextLabel", holder)
            titleLbl.Size = UDim2.new(0.65, 0, 0, 18)
            titleLbl.Position = UDim2.new(0, 12, 0, 8)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Font = Theme.FontBold
            titleLbl.TextSize = 12
            titleLbl.TextColor3 = Theme.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.TextTruncate = Enum.TextTruncate.AtEnd

            local valPill = Instance.new("Frame", holder)
            valPill.Size = UDim2.new(0, 42, 0, 20)
            valPill.Position = UDim2.new(1, -52, 0, 7)
            valPill.BackgroundColor3 = Theme.Surface3
            valPill.BorderSizePixel = 0
            corner(valPill, 6)
            addStroke(valPill, Theme.Primary, 1, 0.45)

            local valLbl = Instance.new("TextLabel", valPill)
            valLbl.Size = UDim2.new(1, 0, 1, 0)
            valLbl.BackgroundTransparency = 1
            valLbl.Font = Theme.FontExtra
            valLbl.TextSize = 10
            valLbl.TextColor3 = Theme.Gold
            valLbl.Text = tostring(cur)

            local barBg = Instance.new("Frame", holder)
            barBg.Size = UDim2.new(1, -24, 0, 5)
            barBg.Position = UDim2.new(0, 12, 0, 38)
            barBg.BackgroundColor3 = Theme.Surface3
            barBg.BorderSizePixel = 0
            corner(barBg, 999)

            local rel0 = (cur - minV) / (maxV - minV)
            local fill = Instance.new("Frame", barBg)
            fill.Size = UDim2.new(rel0, 0, 1, 0)
            fill.BackgroundColor3 = Theme.Primary
            fill.BorderSizePixel = 0
            corner(fill, 999)
            addGradient(fill, Theme.Primary, Theme.Gold, 0)

            local thumb = Instance.new("Frame", holder)
            thumb.Size = UDim2.new(0, 12, 0, 12)
            thumb.Position = UDim2.new(rel0, -6, 0, 34.5)
            thumb.BackgroundColor3 = Theme.Snow
            thumb.BorderSizePixel = 0
            thumb.ZIndex = 6
            corner(thumb, 999)
            addStroke(thumb, Theme.Primary, 1.5, 0)
            local thumbGlow = addGlow(thumb, Theme.Primary, 0.6, UDim2.new(1, 10, 1, 10), UDim2.new(0, -5, 0, -5), 5)

            local function setVisual(v, silent)
                cur = v
                local rel = (v - minV) / (maxV - minV)
                if rel < 0 then rel = 0 end
                if rel > 1 then rel = 1 end
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valLbl.Text = tostring(v)
                thumb.Position = UDim2.new(rel, -6, 0, 34.5)
                if not silent and cfg.Callback then pcall(cfg.Callback, v) end
            end

            local dragging = false
            local function update(x)
                local p, s = barBg.AbsolutePosition, barBg.AbsoluteSize
                if s.X <= 0 then return end
                local raw = (x - p.X) / s.X
                if raw < 0 then raw = 0 end
                if raw > 1 then raw = 1 end
                local v = math.floor(minV + (maxV - minV) * raw + 0.5)
                setVisual(v, false)
            end

            local click = Instance.new("TextButton", holder)
            click.Size = UDim2.new(1, 0, 0, 36)
            click.Position = UDim2.new(0, 0, 0, 22)
            click.BackgroundTransparency = 1
            click.Text = ""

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
                    local clamped = v
                    if clamped < minV then clamped = minV end
                    if clamped > maxV then clamped = maxV end
                    setVisual(clamped, silent)
                end,
                Sync = function() setVisual(cur, true) end,
            }

            UI:registerUpdater(function()
                if cfg.NameKey then
                    titleLbl.Text = UI.tr(cfg.NameKey)
                else
                    titleLbl.Text = cfg.Name or "Slider"
                end
            end)
            if cfg.NameKey then
                titleLbl.Text = UI.tr(cfg.NameKey)
            else
                titleLbl.Text = cfg.Name or "Slider"
            end

            holder.MouseEnter:Connect(function()
                TweenService:Create(holder, TweenInfo.new(0.15), { BackgroundTransparency = 0.12 }):Play()
            end)
            holder.MouseLeave:Connect(function()
                TweenService:Create(holder, TweenInfo.new(0.15), { BackgroundTransparency = 0.25 }):Play()
            end)

            if cfg.FeatureId then
                self.window.handles[cfg.FeatureId] = handle
                self.window.featureSetters[cfg.FeatureId] = function(v) handle.SetValue(v, true) end
            end
            return handle
        end

        function tab:CreateButton(cfg)
            cfg = cfg or {}
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -4, 0, 40)
            holder.BackgroundColor3 = cfg.Danger and Color3.fromRGB(44, 16, 22) or Theme.Surface2
            holder.BackgroundTransparency = 0.2
            holder.BorderSizePixel = 0
            corner(holder, 10)
            addStroke(holder, cfg.Danger and Theme.Danger or Theme.Border, 1, 0.35)
            addTopHighlight(holder)

            local btn = Instance.new("TextButton", holder)
            btn.Size = UDim2.new(1, 0, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Font = Theme.FontBold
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

            local hoverColor = cfg.Danger and Color3.fromRGB(76, 24, 34) or Theme.Primary
            btn.MouseEnter:Connect(function()
                TweenService:Create(holder, TweenInfo.new(0.15), {
                    BackgroundColor3 = hoverColor,
                    BackgroundTransparency = 0.75
                }):Play()
            end)
            btn.MouseLeave:Connect(function()
                TweenService:Create(holder, TweenInfo.new(0.15), {
                    BackgroundColor3 = cfg.Danger and Color3.fromRGB(44, 16, 22) or Theme.Surface2,
                    BackgroundTransparency = 0.2
                }):Play()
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