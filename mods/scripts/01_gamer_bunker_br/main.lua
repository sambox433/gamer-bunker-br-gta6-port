-- MOD GAMER BUNKER BR — MENU DOS MODS (Organizado + Fiat Uno Real + Todos 2714 Personagens SEM LOOP)
-- Zero loop por quadro (on_frame = 0!) -> 100% prioridade em desempenho/FPS!
-- F4 -> Unico botao do MOD GAMER BUNKER BR (F7 100% livre para camera!)

local OWNER = "GBBR_ModMenu"
local last_car = nil
local last_ladder = nil

-- ===== PERSONAGEM FIXO SEM LOOP (PAUSA AUTOSAVE AUTOMATICAMENTE VIA VI_CHANGE_PLAYER_PED!) =====
local own_ped = nil
local custom_ped = nil
local custom_nome = nil
local saved_outfit_keys = {}

local function in_vehicle(ped)
  if not ped then return false end
  local ok, veh = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", ped, false)
  return ok and veh ~= nil and veh ~= false
end

local function ped_exists(ped)
  if not ped then return false end
  local ok, ex = pcall(vh.native, "ENTITY::DOES_ENTITY_EXIST", ped)
  return ok and ex == true
end

local function park_ped(ped, parked)
  if not ped_exists(ped) then return end
  pcall(vh.native, "ENTITY::SET_ENTITY_VISIBLE", ped, not parked)
  pcall(vh.native, "ENTITY::SET_ENTITY_INVINCIBLE", ped, parked)
  pcall(vh.native, "ENTITY::FREEZE_ENTITY_POSITION", ped, parked)
  pcall(vh.native, "ENTITY::SET_ENTITY_COLLISION", ped, not parked, not parked, false)
end

local function feet_coords(ped)
  local ok, at = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", ped, false)
  if not ok or not at then return nil, false end
  -- Raycast de cima (+1.5m) para baixo (-10m) para sempre achar o chao solido mesmo em ladeiras/escadas ou animais baixos
  local from = { x = at.x, y = at.y, z = at.z + 1.5 }
  local to   = { x = at.x, y = at.y, z = at.z - 10.0 }
  local ok_r, hit = pcall(vh.raycast, from, to, { ignore = ped })
  if ok_r and hit and hit.pos then
    return { x = at.x, y = at.y, z = hit.pos.z + 0.15 }, true
  end
  return { x = at.x, y = at.y, z = at.z + 0.35 }, false
end

local function place_on_ground(ped, pos)
  if not ped or not pos then return end
  -- SET_ENTITY_COORDS (evbbbbf) coloca os PES do personagem em pos.z (acima da terra, NUNCA debaixo do chao!)
  pcall(vh.native, "ENTITY::SET_ENTITY_COORDS", ped, pos, false, false, false, false, -1.0)
end

local function switch_to_ped(target)
  local pid = vh.native("PLAYER::GET_PLAYER_INDEX") or 0
  local ok = pcall(vh.native, 0x0AB768C90340657C, pid, target, false, true, false)
  if not ok then return false end
  for _ = 1, 12 do
    if vh.native("PLAYER::PLAYER_PED_ID") == target then
      return true
    end
    vh.wait(0)
  end
  return vh.native("PLAYER::PLAYER_PED_ID") == target
end

local function virar_personagem_fixo(key, nome)
  if not key then
    vh.notify("Personagem nao encontrado: " .. tostring(nome))
    return
  end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  if in_vehicle(me) then
    vh.notify("Saia do veiculo primeiro (fique a pe) para trocar de personagem!")
    return
  end

  -- Se o jogador estava transformado pelo menu antigo do F4 (ViceMenu), volta ao original primeiro
  -- e espera 3 quadros para o guardSaves() do ViceMenu desligar o loop de vez!
  if not own_ped then
    local ok_back, did_back = pcall(vh.back_to_own)
    if ok_back and did_back then
      for _ = 1, 4 do vh.wait(0) end
      me = vh.native("PLAYER::PLAYER_PED_ID") or me
    end
  end

  -- Pausa o autosave por 10 min (renovado a cada 10s) -> ZERO loop de 60s e ZERO mensagem atrapalhando!
  pcall(vh.hold_saves, 600000)

  local at = vh.native("ENTITY::GET_ENTITY_COORDS", me, false)
  local feet, stood = feet_coords(me)
  local heading = vh.native("ENTITY::GET_ENTITY_HEADING", me) or 0.0
  if not at then return end

  -- Spawna SEMPRE acima da superficie (+1.1m acima do chao) para nunca nascer enterrado nem cair no limbo!
  local spawn_pos = stood and { x = feet.x, y = feet.y, z = feet.z + 1.1 } or { x = at.x, y = at.y, z = at.z + 0.5 }

  park_ped(me, true)
  local novo = vh.spawn_ped(key, spawn_pos, heading)
  if not novo then
    park_ped(me, false)
    if not custom_ped then pcall(vh.hold_saves, 0) end
    vh.notify("O jogo recusou o modelo: " .. tostring(nome))
    return
  end
  pcall(vh.entity_owner, novo, OWNER)

  if stood and feet then
    place_on_ground(novo, feet)
  end

  if not switch_to_ped(novo) then
    pcall(vh.delete_entity, novo)
    park_ped(me, false)
    if not custom_ped then pcall(vh.hold_saves, 0) end
    vh.notify("Nao foi possivel trocar agora. Tente em local aberto.")
    return
  end

  if not own_ped then
    own_ped = me
  else
    if me ~= own_ped and me ~= novo then
      pcall(vh.delete_entity, me)
    end
  end
  custom_ped = novo
  custom_nome = nome or vh.model_name(key) or "Personalizado"
  -- Reforca a pausa do autosave apos a troca
  pcall(vh.hold_saves, 600000)
  vh.notify(custom_nome .. " FIXO (SEM LOOP)! Autosave pausado - volte ao original p/ salvar!")
end

local function voltar_personagem_original()
  if not own_ped then
    pcall(vh.hold_saves, 0)
    pcall(vh.back_to_own)
    vh.notify("Voce ja esta no seu personagem original. Autosave ativo!")
    return
  end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if me and in_vehicle(me) then
    vh.notify("Saia do veiculo primeiro para voltar ao personagem original!")
    return
  end
  if not ped_exists(own_ped) then
    own_ped = nil
    custom_ped = nil
    custom_nome = nil
    pcall(vh.hold_saves, 0)
    vh.notify("Personagem original foi substituido pelo jogo. Autosave reativado!")
    return
  end
  if me then
    local feet, stood = feet_coords(me)
    local at = stood and feet or vh.native("ENTITY::GET_ENTITY_COORDS", me, false)
    local heading = vh.native("ENTITY::GET_ENTITY_HEADING", me) or 0.0
    if at then
      place_on_ground(own_ped, at)
    end
    pcall(vh.native, "ENTITY::SET_ENTITY_HEADING", own_ped, heading)
    park_ped(me, true)
  end
  park_ped(own_ped, false)
  if switch_to_ped(own_ped) then
    if custom_ped and custom_ped ~= own_ped then
      pcall(vh.delete_entity, custom_ped)
    end
    own_ped = nil
    custom_ped = nil
    custom_nome = nil
    pcall(vh.hold_saves, 0)
    vh.notify("Voltou ao personagem original! Autosave reativado - pode salvar o jogo!")
  else
    park_ped(own_ped, true)
    if me then park_ped(me, false) end
    vh.notify("O jogo nao deixou voltar agora. Tente em local aberto.")
  end
end

-- Renova a pausa do autosave a cada 10s (0.000% CPU!) enquanto estiver usando skin fixa
vh.every(10000, function()
  if own_ped and custom_ped then
    local cur = vh.native("PLAYER::PLAYER_PED_ID")
    if cur and cur ~= custom_ped then
      -- O jogo trocou o jogador sozinho (missao / load / respawn): limpa e libera o autosave!
      if ped_exists(own_ped) then park_ped(own_ped, false) end
      if ped_exists(custom_ped) then pcall(vh.delete_entity, custom_ped) end
      own_ped = nil
      custom_ped = nil
      custom_nome = nil
      pcall(vh.hold_saves, 0)
    else
      pcall(vh.hold_saves, 600000)
    end
  end
end)

-- ===== HABILIDADES DE ANIMAL =====
local function animal_pular()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  pcall(vh.native, "ENTITY::FREEZE_ENTITY_POSITION", me, false)
  local dst = vh.native("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", me, { x = 0.0, y = 1.0, z = 1.6 })
  if dst then
    pcall(vh.native, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", me, dst, false, false, false, 0.0)
  end
end

local function animal_voar()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  local ok, bird = pcall(vh.native, "ENTITY::_GET_IS_BIRD", me)
  if not (ok and bird) then
    vh.notify("Apenas passaros/aves podem voar!")
    return
  end
  local dst = vh.native("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", me, { x = 0.0, y = 60.0, z = 25.0 })
  if dst then
    pcall(vh.native, "TASK::TASK_FLY_TO_COORD", me, 1.0, dst, true, false)
  end
end

-- ===== ROUPAS & VISUAL (PECAS VESTIDAS DO PERSONAGEM) =====
local function salvar_pecas_atuais()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  local ok, pieces = pcall(vh.ped_worn_keys, me)
  if not ok or type(pieces) ~= "table" or #pieces == 0 then
    vh.notify("Nao foi possivel ler as roupas deste modelo.")
    return
  end
  saved_outfit_keys = {}
  for _, p in ipairs(pieces) do
    if p.key and #p.key == 12 then
      saved_outfit_keys[#saved_outfit_keys + 1] = p.key
    end
  end
  vh.notify("Visual salvo! (" .. tostring(#saved_outfit_keys) .. " pecas de roupa)")
end

local function aplicar_pecas_salvas()
  if #saved_outfit_keys == 0 then
    vh.notify("Salve um visual primeiro (ou copie de um NPC proximo)!")
    return
  end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  local applied = 0
  for _, k in ipairs(saved_outfit_keys) do
    local ok, res = pcall(vh.ped_worn_equip, me, k)
    if ok and res then applied = applied + 1 end
  end
  vh.notify("Aplicadas " .. tostring(applied) .. " pecas de roupa!")
end

local function copiar_roupa_npc_proximo()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  local ok_n, near = pcall(vh.nearby, "peds", 25.0)
  if not ok_n or type(near) ~= "table" then
    vh.notify("Nenhum NPC proximo encontrado!")
    return
  end
  local alvo = nil
  for _, p in ipairs(near) do
    if p ~= me and p ~= own_ped then
      alvo = p
      break
    end
  end
  if not alvo then
    vh.notify("Chegue perto de um NPC para copiar a roupa dele!")
    return
  end
  local ok, pieces = pcall(vh.ped_worn_keys, alvo)
  if not ok or type(pieces) ~= "table" or #pieces == 0 then
    vh.notify("Nao foi possivel ler as roupas desse NPC.")
    return
  end
  saved_outfit_keys = {}
  local applied = 0
  for _, p in ipairs(pieces) do
    if p.key and #p.key == 12 then
      saved_outfit_keys[#saved_outfit_keys + 1] = p.key
      local ok_e, res = pcall(vh.ped_worn_equip, me, p.key)
      if ok_e and res then applied = applied + 1 end
    end
  end
  vh.notify("Copiadas " .. tostring(applied) .. "/" .. tostring(#saved_outfit_keys) .. " pecas do NPC!")
end

-- ===== FIAT UNO DE FIRMA COM ESCADA (HATCH COMPACTO REAL DO GTA VI!) =====
local com_escada = true
local uno_modelo_idx = 1
local UNO_BASES = {
  { nome = "Blista Compact (Hatch Quadrado)", modelo = "blista2" },
  { nome = "Akane (Hatch Compacto)",          modelo = "akane" },
  { nome = "Futo (Quadradao Classico)",       modelo = "futo" },
}
local cor_idx = 1
local CORES = {
  { nome = "Branco Firma",  rgb = "#F4F4F4" },
  { nome = "Prata Firma",   rgb = "#C4C8CC" },
  { nome = "Rosa Choque",   rgb = "#FF1493" },
  { nome = "Vermelho Uno",  rgb = "#B81818" },
  { nome = "Azul Mille",    rgb = "#1A4080" },
  { nome = "Preto Ninja",   rgb = "#121418" },
}
local placa_idx = 1
local PLACAS = { "UNO 1000", "BUNKERBR", "ESCADA 1", "MILLE 96" }
local turbo_idx = 2
local TURBOS = {
  { nome = "1.0 Original",    power = 1.0, top = 0.0 },
  { nome = "Firma c/ Escada", power = 2.8, top = 65.0 },
  { nome = "Uno Foguete MAX", power = 5.5, top = 140.0 },
}

local LADDERS = {
  "p_acc_ladder_01a",
  "p_acc_ladder_01b",
  "p_ladder_climb_01",
  "p_ladder_nonclimb_01",
  "prop_am_stepladder_02a",
}

local function limpar_spawn_anterior()
  if last_ladder then
    pcall(vh.delete_entity, last_ladder)
    last_ladder = nil
  end
  if last_car then
    pcall(vh.delete_entity, last_car)
    last_car = nil
  end
end

local function aplicar_turbo(car, t)
  if not car or not t then return end
  pcall(vh.native, "VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", car, t.power)
  if t.top > 0.0 then
    pcall(vh.native, "VEHICLE::MODIFY_VEHICLE_TOP_SPEED", car, t.top)
  end
end

local function spawnar_veiculo(model_name, cor_rgb, placa_txt, colocar_escada, turbo_cfg)
  local key = vh.find_model(model_name)
  if not key then
    vh.notify("Modelo nao disponivel: " .. tostring(model_name))
    return nil
  end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return nil end
  local at = vh.native("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", me, { x = 0.0, y = 5.0, z = 0.3 })
  local heading = vh.native("ENTITY::GET_ENTITY_HEADING", me) or 0.0

  limpar_spawn_anterior()

  local car = vh.spawn_vehicle(key, at, heading)
  if not car then
    vh.notify("O jogo recusou o veiculo: " .. tostring(model_name))
    return nil
  end
  last_car = car
  pcall(vh.entity_owner, car, OWNER)

  if cor_rgb then
    pcall(vh.vehicle_paint_nearest, car, 1, cor_rgb)
  end
  if placa_txt then
    pcall(vh.vehicle_plate_set, car, placa_txt)
  end

  local escada_ok = false
  if colocar_escada then
    for _, lname in ipairs(LADDERS) do
      local lkey = vh.find_model(lname)
      if lkey then
        local lad = vh.spawn_object(lkey, at, heading)
        if lad then
          last_ladder = lad
          pcall(vh.entity_owner, lad, OWNER)
          pcall(vh.native, "ENTITY::SET_ENTITY_COLLISION", lad, false, false, false)
          -- Assinatura exata do GTA VI: eeivvbbbbi (dois vetores: offset e rotacao!)
          pcall(
            vh.native,
            "ENTITY::ATTACH_ENTITY_TO_ENTITY",
            lad, car, 0,
            { x = 0.0, y = -0.1, z = 0.88 },
            { x = 0.0, y = 90.0, z = 90.0 },
            false, false, false, false, 2
          )
          escada_ok = true
          break
        end
      end
    end
  end

  if turbo_cfg then
    aplicar_turbo(car, turbo_cfg)
  end
  pcall(vh.native, "PED::SET_PED_INTO_VEHICLE", me, car, -1)
  return car, escada_ok
end

local function spawnar_uno()
  local chosen_model = UNO_BASES[uno_modelo_idx].modelo
  local is_real = false
  local ok_v, list = pcall(vh.vehicles)
  if ok_v and list then
    for _, v in ipairs(list) do
      if v.addon then
        local n = string.lower(tostring(v.name or "") .. " " .. tostring(v.shown or ""))
        if string.find(n, "uno", 1, true) or string.find(n, "fiat", 1, true) then
          chosen_model = v.name
          is_real = true
          break
        end
      end
    end
  end
  local car, esc = spawnar_veiculo(
    chosen_model,
    CORES[cor_idx].rgb,
    PLACAS[placa_idx],
    com_escada,
    TURBOS[turbo_idx]
  )
  if car then
    local lbl = is_real and ("Fiat Uno 3D (" .. chosen_model .. ")") or ("Uno Firma [" .. chosen_model .. "]")
    vh.notify(lbl .. (esc and " + Escada!" or "") .. " - " .. TURBOS[turbo_idx].nome)
  end
end

-- ===== CATEGORIAS REAIS DE TODOS OS 325 VEICULOS DO GTA VI =====
local CATEGORIAS = {
  { nome = "Carros Compactos & Hatch", modelos = { "akane", "blista2" } },
  { nome = "Carros Esportivos, Super & Hyper", modelos = { "banshee", "carbonizzare", "comet7", "cometretro", "coquette", "coquette4", "elegy", "growler", "italirsx", "jugular", "neon", "furia", "tempesta", "vitello", "emerus", "thrax", "zorrusso", "cheetah2", "coquette2", "infernus2", "lasso", "mambagt", "wymankitcar", "raiden", "schutzen" } },
  { nome = "Carros Sedas, Coupes & Luxo", modelos = { "animus", "asterope2", "bogan", "buffalo", "buffalo6", "chavosxs", "emperor", "feroci", "greta", "grouse", "impaler5", "intruder", "lowline", "meritlx", "pmp700", "primo", "schafter3", "schafters", "stanier", "stanierg2", "sugoi", "sultan", "tailgater2", "vstr", "willard", "arcturus", "cypher", "dominator7", "drafter", "fr36", "futo", "penumbra", "penumbraff", "vectre", "jubilee", "paragon", "windsor2", "vigero3", "zion2" } },
  { nome = "Carros Muscle & Classicos", modelos = { "buccaneer", "chino", "deviant", "dominator", "dominator9", "dominatorclassic", "gauntlet4", "gauntlet5", "phoenix", "ruiner", "stallion", "transgressor", "tulip", "tulip2", "vamos", "devanity", "impaler6", "manana", "parkland", "sentinelclassic2", "stanier55", "sungrazer", "woodland", "hermes", "hustler", "slamvan" } },
  { nome = "SUVs, Caminhonetes & Off-Road", modelos = { "aleutian", "allander", "astron", "baller2", "baller8", "cavalcade3", "dorado", "dubsta", "granger", "granger3600lx", "gresleyxt", "hellion", "landstalker2", "montagne", "montagnexl", "reblagts", "toros", "xls", "bison", "bison1800", "bison3800", "bison900", "bobcatxl", "caracara4x4", "contender", "crawler", "declasse500", "ganado", "kamacho", "montagnepu", "picador", "rancher", "rebel", "reclaimer", "reclaimerclassic", "riata", "riataclassic", "sandkingxt", "walton", "yosemite", "yosemite1500", "bandito", "bfinjection4", "bison4", "dominatorbuggy", "marshall", "mesa", "outlaw", "swamp", "wastelander" } },
  { nome = "Motos, Quadriciclos & Bikes", modelos = { "alvinov1", "avarus", "carbonrs", "cliffhanger", "double", "enduro", "esskey", "fcr", "lectro", "manchez", "nightblade2", "pulsebike", "ragno", "sanchez", "sfb1000", "sovereign107", "zombieb", "blast", "blazer4", "verus", "aphid", "bmx", "cruiser", "crusher", "eboost", "erode", "lombike", "mobilityscooter", "nimbe", "scorcher", "tribike", "wheelchair" } },
  { nome = "Onibus", modelos = { "airbus", "bus2", "coach", "rentalbus", "shuttle" } },
  { nome = "Vans & Utilitarios", modelos = { "boxville", "burrito", "journey", "minivan", "moocher", "rumpo", "shifter", "speedo", "spritz", "taco", "trotter", "vivanite", "voyager", "youga2", "yougaxl", "caddy", "caddy2", "golfcarthotrod", "iota", "muckspreader" } },
  { nome = "Caminhoes, Construcao & Tratores", modelos = { "benson", "biff", "guardiantx2", "hauler", "mb210", "mule", "packer", "phantom3", "rubble", "tiptruck", "towtruck", "bulldozer", "crane", "digger", "dump", "telehandler", "baletrailer", "furrowtc2350", "graintrailer", "sprayer", "spreader", "tractor2", "airtug", "forklift", "ripley", "freighttrailer", "quadtrailer", "traileradvert", "trailerbaggage1", "trailerbaggage2", "trailerboats1", "trailerboats2", "trailerboats3", "trailerboats4", "trailerboats5", "trailerbox", "trailercar", "trailerfood", "trailerfuel", "trailergenerator", "trailergooseneck", "trailerjetfuel", "trailerlivestock", "trailermotorbike", "trailers", "trailersmall", "trailersmoker", "trailertip", "traileruld1", "traileruld2", "trailerwyman", "airmule", "freight", "freightcar", "freightgrain", "metromule", "metrotrain2", "tankercar", "train", "traincar2" } },
  { nome = "Policia, Bombeiros, Ambulancia & Militar", modelos = { "brigade", "crake", "polmav", "riot", "firetruk2", "ambulance", "ambulance2", "stockade", "apc", "cargobob", "lazer", "patriot3", "rhino", "ridgway", "valkyrie", "coastguard" } },
  { nome = "Barcos, Jet Skis & Iates", modelos = { "blade500", "clarion", "nepa", "rhode", "speeder700gt", "squalo", "azure", "seashark", "sedna", "bombora", "dinghy", "lurepredator", "skivvy", "tao", "cretacean", "fortune", "hemming", "calder", "dibnah", "seaenchantress", "shasa", "torlan", "yakuruna", "marquis", "airgator", "seacab", "flatdeck", "pontoon", "inflatableflamingo", "inflatabletowring", "kayak" } },
  { nome = "Avioes & Helicopteros", modelos = { "216cstreamer", "buzzard", "dodo", "duster", "duster2", "dzy", "dzy200", "dzy80", "jet", "jet2", "mallard", "mammatus", "maverick", "nimbus", "seasparrow", "shamal", "supervolito", "swift", "volatus" } },
}

-- ===== POLICIA & PROCURADO TOTAL (LIMPA ESTRELAS + HEAT + ROSTO/ROUPA/CARRO!) =====
local nunca_procurado = false

local function limpar_procurado_total(silencioso)
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  -- 1) Limpa estrelas normais (no personagem atual e no original se estiver de skin)
  pcall(vh.native, "PLAYER::CLEAR_PLAYER_WANTED_LEVEL", me)
  if own_ped and ped_exists(own_ped) then
    pcall(vh.native, "PLAYER::CLEAR_PLAYER_WANTED_LEVEL", own_ped)
  end
  -- 2) Cancela chamados/relatorios policiais ativos
  pcall(vh.native, 0x898F4E904B06F050) -- CANCEL_ALL_POLICE_REPORTS
  -- 3) Limpa o HEAT do GTA VI (estrelas vermelhas de busca + rosto/roupa/carro conhecidos!)
  pcall(vh.game_field_set, me, "police.heat_tier", 0)
  pcall(vh.game_field_set, me, "police.known_look.appearance", 0)
  pcall(vh.game_field_set, me, "police.known_look.clothing", 0)
  pcall(vh.game_field_set, me, "police.known_look.vehicle", 0)
  if own_ped and ped_exists(own_ped) then
    pcall(vh.game_field_set, own_ped, "police.heat_tier", 0)
  end
  if not silencioso then
    vh.notify("Policia 100% ZERADA! (Estrelas + Heat + Reconhecimento limpos!)")
  end
end

local function definir_procurado(nivel)
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  if nivel <= 0 then
    limpar_procurado_total(false)
    return
  end
  nunca_procurado = false
  pcall(vh.native, "PLAYER::SET_MAX_WANTED_LEVEL", 5)
  pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, false)
  pcall(vh.native, "PLAYER::_SET_DISABLE_PLAYER_WANTED_LEVEL", me, false)
  pcall(vh.native, "PLAYER::CLEAR_PLAYER_WANTED_LEVEL", me)
  pcall(vh.native, "PLAYER::VI_RAISE_PLAYER_WANTED_LEVEL", me, nivel)
  vh.notify("Nivel de procurado definido para " .. tostring(nivel) .. " estrela(s)!")
end

vh.every(2000, function()
  if nunca_procurado then
    local me = vh.native("PLAYER::PLAYER_PED_ID")
    if me then
      pcall(vh.native, "PLAYER::SET_MAX_WANTED_LEVEL", 0)
      pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, true)
      limpar_procurado_total(true)
    end
  end
end)

-- ===== RADIO SPOTIFY / MUSICA (CONTROLE DIRETO NO F4 + AUTO-MUTE DA RADIO DO CARRO!) =====
local spotify_auto_mute = true
local spotify_seq = 0

local function silenciar_radio_carro(mudo)
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
  if ok_v and car then
    -- VI_SET_ENTITY_RADIO_VOLUME (0x3ABE57D595F9AD3F, "efb" -> "b")
    pcall(vh.native, 0x3ABE57D595F9AD3F, car, mudo and 0.0 or 1.0, true)
  end
  pcall(vh.native, 0x3ABE57D595F9AD3F, me, mudo and 0.0 or 1.0, true)
end

local function ler_musica_spotify()
  local ok, raw = pcall(vh.read_file, "spotify_now.txt")
  if not ok or not raw or raw == "" then
    return nil, nil
  end
  raw = string.gsub(raw, "[\r\n]+", "")
  local st, label = string.match(raw, "^([^|]+)|(.+)$")
  return st, label
end

local function enviar_cmd_spotify(cmd, aviso)
  spotify_seq = spotify_seq + 1
  local ok_w = pcall(vh.write_file, "spotify_cmd.txt", cmd .. "|" .. tostring(spotify_seq) .. "|" .. tostring(vh.ticks()))
  if not ok_w then
    vh.notify("Nao foi possivel enviar comando Spotify.")
    return
  end
  if spotify_auto_mute and (cmd == "playpause" or cmd == "next" or cmd == "prev") then
    silenciar_radio_carro(true)
  end
  if aviso then vh.notify(aviso) end
  if cmd == "playpause" or cmd == "next" or cmd == "prev" then
    vh.after(450, function()
      local st, label = ler_musica_spotify()
      if label and st and st ~= "OFF" then
        vh.notify("Spotify (" .. st .. "): " .. label)
      end
    end)
  end
end

-- ===== MONTAGEM DO MENU MOD GAMER BUNKER BR =====
local root = vh.page("MOD GAMER BUNKER BR")
local p_policia = vh.page("Policia & Nivel de Procurado")
local p_spotify = vh.page("Radio Spotify / Musica")
local p_uno = vh.page("Fiat Uno c/ Escada")
local p_garagem = vh.page("Garagem Organizada (325)")
local p_ped = vh.page("Personagem Fixo (SEM LOOP!)")
local p_roupas = vh.page("Roupas & Visual")
local p_tools = vh.page("Ferramentas do Veiculo")

root:info("MENU DOS MODS  •  F4 abre/volta  •  Zero perda de FPS")
root:action("LIMPAR POLICIA AGORA (Estrelas + Heat Total)", function()
  limpar_procurado_total(false)
end)
root:link("Radio Spotify / Musica (Tocar no Jogo)", p_spotify)
root:link("Policia & Nivel de Procurado (0 a 5 Estrelas)", p_policia)
root:link("Personagem Fixo — TODOS 2.714 (SEM LOOP!)", p_ped)
root:link("Fiat Uno de Firma c/ Escada", p_uno)
root:link("Garagem Organizada (Carros, Onibus, Motos...)", p_garagem)
root:link("Roupas & Visual do Personagem", p_roupas)
root:link("Ferramentas do Veiculo Atual", p_tools)
root:action("Cheats Extras (Deus, Armas, Policia, Clima, Teleporte...)", function()
  vh.back()
end)

-- Submenu: Radio Spotify / Musica
p_spotify:info("Funciona c/ Spotify App, Spotify Web e YouTube Music!")
p_spotify:action("Tocar / Pausar Spotify", function()
  enviar_cmd_spotify("playpause", "Spotify: Tocar / Pausar")
end)
p_spotify:action("Proxima Musica (>>)", function()
  enviar_cmd_spotify("next", "Spotify: Proxima musica >>")
end)
p_spotify:action("Musica Anterior (<<)", function()
  enviar_cmd_spotify("prev", "Spotify: Musica anterior <<")
end)
p_spotify:action("Volume Spotify +10%", function()
  enviar_cmd_spotify("vol_up", "Spotify: Volume +10%")
end)
p_spotify:action("Volume Spotify -10%", function()
  enviar_cmd_spotify("vol_down", "Spotify: Volume -10%")
end)
p_spotify:action("Ver Musica Tocando Agora", function()
  local st, label = ler_musica_spotify()
  if label and st ~= "OFF" then
    vh.notify("Tocando (" .. tostring(st) .. "): " .. label)
  else
    vh.notify("Abra o Spotify (App ou open.spotify.com) no PC para ouvir!")
  end
end)
p_spotify:toggle("Auto-Silenciar Radio do Carro ao Usar Spotify", spotify_auto_mute, function(on)
  spotify_auto_mute = on
  vh.notify(on and "Radio do carro sera silenciada ao usar Spotify!" or "Auto-silenciar radio do carro desativado.")
end)
p_spotify:action("Silenciar Radio Original do Carro Agora", function()
  silenciar_radio_carro(true)
  vh.notify("Radio original do carro silenciada!")
end)
p_spotify:action("Restaurar Radio Original do Carro", function()
  silenciar_radio_carro(false)
  vh.notify("Radio original do carro restaurada!")
end)
p_spotify:action("Abrir Spotify Web no Navegador", function()
  enviar_cmd_spotify("open_web", "Abrindo open.spotify.com no navegador...")
end)

-- Submenu: Policia & Nivel de Procurado
p_policia:info("Limpa estrelas normais, estrelas vermelhas (Heat) e busca!")
p_policia:action("LIMPAR POLICIA TOTAL (Zerar Tudo Agora)", function()
  limpar_procurado_total(false)
end)
p_policia:toggle("Nunca Procurado (Policia Ignora Voce)", nunca_procurado, function(on)
  nunca_procurado = on
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if on then
    pcall(vh.native, "PLAYER::SET_MAX_WANTED_LEVEL", 0)
    if me then pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, true) end
    limpar_procurado_total(true)
    vh.notify("Nunca Procurado ATIVADO! Policia nao vai mais te perseguir.")
  else
    pcall(vh.native, "PLAYER::SET_MAX_WANTED_LEVEL", 5)
    if me then
      pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, false)
      pcall(vh.native, "PLAYER::_SET_DISABLE_PLAYER_WANTED_LEVEL", me, false)
    end
    vh.notify("Nunca Procurado desativado (policia normal).")
  end
end)
p_policia:action("Colocar 1 Estrela", function() definir_procurado(1) end)
p_policia:action("Colocar 2 Estrelas", function() definir_procurado(2) end)
p_policia:action("Colocar 3 Estrelas", function() definir_procurado(3) end)
p_policia:action("Colocar 4 Estrelas", function() definir_procurado(4) end)
p_policia:action("Colocar 5 Estrelas (MAXIMO)", function() definir_procurado(5) end)
p_policia:action("Ver Status Atual (Estrelas + Heat)", function()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  local ok_w, stars = pcall(vh.native, "PLAYER::GET_PLAYER_WANTED_LEVEL", me)
  local ok_h, heat = pcall(vh.game_field, me, "police.heat_tier")
  vh.notify("Estrelas: " .. tostring(ok_w and stars or 0) .. " | Heat (Busca): " .. tostring(ok_h and heat or 0))
end)

-- Submenu: Fiat Uno c/ Escada
p_uno:info("Base real: Blista Compact / Akane / Futo")
p_uno:action("SPAWNAR FIAT UNO AGORA", spawnar_uno)
local uno_nomes = {}
for i, b in ipairs(UNO_BASES) do uno_nomes[i] = b.nome end
p_uno:choice("Modelo Base", uno_nomes, uno_modelo_idx, function(i) uno_modelo_idx = i end)
p_uno:toggle("Escada no Teto (Firma)", com_escada, function(on) com_escada = on end)
local cor_nomes = {}
for i, c in ipairs(CORES) do cor_nomes[i] = c.nome end
p_uno:choice("Cor do Uno", cor_nomes, cor_idx, function(i)
  cor_idx = i
  if last_car then pcall(vh.vehicle_paint_nearest, last_car, 1, CORES[cor_idx].rgb) end
end)
p_uno:choice("Placa", PLACAS, placa_idx, function(i) placa_idx = i end)
local turbo_nomes = {}
for i, t in ipairs(TURBOS) do turbo_nomes[i] = t.nome end
p_uno:choice("Motor / Potencia", turbo_nomes, turbo_idx, function(i)
  turbo_idx = i
  if last_car then aplicar_turbo(last_car, TURBOS[turbo_idx]) end
end)
p_uno:action("Remover Uno Anterior", function()
  limpar_spawn_anterior()
  vh.notify("Uno removido.")
end)

-- Submenu: Garagem Organizada
p_garagem:info("Carros em Carros, Onibus em Onibus, Motos em Motos")
for _, cat in ipairs(CATEGORIAS) do
  local sub = vh.page(cat.nome .. " (" .. #cat.modelos .. ")")
  for _, mname in ipairs(cat.modelos) do
    sub:action(mname, function()
      local c = spawnar_veiculo(mname, nil, "BUNKERBR", false, nil)
      if c then vh.notify("Spawnado: " .. mname) end
    end)
  end
  p_garagem:link(cat.nome .. " (" .. #cat.modelos .. ")", sub)
end

-- Submenu: Personagem Fixo (TODOS OS 2.714 DO JOGO — SEM LOOP DE 60s!)
p_ped:info("Autosave pausado automaticamente -> NUNCA volta sozinho!")
p_ped:info("Para salvar o jogo manualmente, clique em VOLTAR AO ORIGINAL.")
p_ped:action("VOLTAR AO ORIGINAL (Reativa Autosave p/ Salvar)", voltar_personagem_original)
p_ped:action("Virar MANDY (Fixa - Sem Loop)", function()
  virar_personagem_fixo(vh.find_model("cs_mandy"), "Mandy")
end)
p_ped:action("Virar LINDA (Fixa - Sem Loop)", function()
  virar_personagem_fixo(vh.find_model("cs_linda"), "Linda")
end)
p_ped:action("Virar LUIS (Fixa - Sem Loop)", function()
  virar_personagem_fixo(vh.find_model("cs_luis"), "Luis")
end)
p_ped:action("Virar MALEEK RIVERS (Fixa - Sem Loop)", function()
  virar_personagem_fixo(vh.find_model("cs_maleek_rivers"), "Maleek Rivers")
end)
p_ped:action("Buscar QUALQUER Personagem ou Animal por Nome...", function()
  vh.ask_text("Digite parte do nome (ex: mandy, bear, cat, dog, whale, police)", "mandy", function(txt)
    local k = vh.find_model(txt)
    local chosen = txt
    if not k then
      local q = string.lower(txt)
      for _, p in ipairs(vh.peds() or {}) do
        local nm = string.lower(tostring(p.name or ""))
        local sh = string.lower(tostring(p.shown or ""))
        if string.find(nm, q, 1, true) or string.find(sh, q, 1, true) then
          k = p.key
          chosen = p.shown or p.name
          break
        end
      end
    end
    virar_personagem_fixo(k, chosen)
  end)
end)

-- Categorias automaticas de TODOS os 2.714 peds do GTA VI (SEM LOOP!)
local PED_CATS = {
  { titulo = "Historia & Principais (Mandy, Lucia, Jason...)", itens = {} },
  { titulo = "Animais (Urso, Gato, Cao, Cavalo, Baleia...)",   itens = {} },
  { titulo = "Especiais, Gangues & Eventos",                   itens = {} },
  { titulo = "Policia, Seguranca, Bombeiros & Militar",        itens = {} },
  { titulo = "Praia, Festa, Musica & Esporte",                 itens = {} },
  { titulo = "Civis Femininos",                                itens = {} },
  { titulo = "Civis Masculinos",                               itens = {} },
  { titulo = "Outros & Add-ons",                               itens = {} },
}

local ok_p, all_peds = pcall(vh.peds)
if ok_p and type(all_peds) == "table" then
  for _, p in ipairs(all_peds) do
    local nm = string.lower(tostring(p.name or ""))
    local idx = 8
    if p.addon then
      idx = 8
    elseif (string.sub(nm, 1, 2) == "cr" and string.sub(nm, 4, 4) == "_") or string.sub(nm, 1, 4) == "a_c_" then
      idx = 2
    elseif string.sub(nm, 1, 3) == "cs_" or string.sub(nm, 1, 7) == "player_" or string.sub(nm, 1, 3) == "ig_" then
      idx = 1
    elseif string.find(nm, "cop", 1, true) or string.find(nm, "pol", 1, true) or string.find(nm, "swat", 1, true)
        or string.find(nm, "guard", 1, true) or string.find(nm, "sec", 1, true) or string.find(nm, "fire", 1, true)
        or string.find(nm, "medic", 1, true) or string.find(nm, "army", 1, true) or string.find(nm, "mil", 1, true)
        or string.find(nm, "sheriff", 1, true) or string.find(nm, "ranger", 1, true) then
      idx = 4
    elseif string.find(nm, "beach", 1, true) or string.find(nm, "bikini", 1, true) or string.find(nm, "swim", 1, true)
        or string.find(nm, "disco", 1, true) or string.find(nm, "club", 1, true) or string.find(nm, "bmx", 1, true)
        or string.find(nm, "sport", 1, true) or string.find(nm, "surf", 1, true) or string.find(nm, "strip", 1, true) then
      idx = 5
    elseif string.sub(nm, 1, 4) == "cmp_" or string.sub(nm, 1, 3) == "ex_" or string.find(nm, "gang", 1, true) then
      idx = 3
    elseif string.find(nm, "_f_", 1, true) or string.sub(nm, 1, 4) == "a_f_" then
      idx = 6
    elseif string.find(nm, "_m_", 1, true) or string.sub(nm, 1, 4) == "a_m_" then
      idx = 7
    end
    local bucket = PED_CATS[idx].itens
    bucket[#bucket + 1] = p
  end
end

for _, cat in ipairs(PED_CATS) do
  if #cat.itens > 0 then
    local sub = vh.page(cat.titulo .. " (" .. #cat.itens .. ")")
    for _, p in ipairs(cat.itens) do
      local lbl = p.shown or p.name
      local pkey = p.key
      sub:action(lbl, function()
        virar_personagem_fixo(pkey, lbl)
      end)
    end
    p_ped:link(cat.titulo .. " (" .. #cat.itens .. ")", sub)
  end
end

local p_anim = vh.page("Habilidades de Animal")
p_anim:info("Funciona quando voce esta transformado em animal")
p_anim:action("Pular (Animal)", animal_pular)
p_anim:action("Voar p/ Frente (Passaros/Aves)", animal_voar)
p_ped:link("Habilidades de Animal (Pular / Voar)", p_anim)

-- Submenu: Roupas & Visual
p_roupas:info("Para trocar roupas completas do Jason/Lucia: va ao Guarda-Roupa da casa ou loja!")
p_roupas:action("Copiar Roupa do NPC mais Proximo", copiar_roupa_npc_proximo)
p_roupas:action("Salvar Pecas de Roupa Atuais", salvar_pecas_atuais)
p_roupas:action("Reaplicar Pecas de Roupa Salvas", aplicar_pecas_salvas)
p_roupas:action("Ver Quantas Pecas Estou Vestindo", function()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  local ok, pieces = pcall(vh.ped_worn, me)
  if ok and type(pieces) == "table" then
    vh.notify("Voce esta vestindo " .. tostring(#pieces) .. " pecas de roupa/acessorios.")
  else
    vh.notify("Este modelo nao expoe pecas individuais de roupa.")
  end
end)

-- Submenu: Ferramentas do Veiculo
p_tools:action("Consertar e Limpar Veiculo", function()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false) or last_car
  if not car then return vh.notify("Entre em um veiculo primeiro!") end
  pcall(vh.native, "VEHICLE::SET_VEHICLE_FIXED", car)
  pcall(vh.native, "VEHICLE::SET_VEHICLE_DIRT_LEVEL", car, 0.0)
  vh.notify("Veiculo zerado!")
end)
p_tools:action("Pintar Veiculo de Rosa Choque", function()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false) or last_car
  if not car then return vh.notify("Entre em um veiculo primeiro!") end
  pcall(vh.vehicle_paint_nearest, car, 1, "#FF1493")
  vh.notify("Pintado de Rosa Choque Gamer Bunker BR!")
end)
p_tools:action("Aplicar Turbo Foguete no Veiculo Atual", function()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false) or last_car
  if not car then return vh.notify("Entre em um veiculo primeiro!") end
  aplicar_turbo(car, TURBOS[3])
  vh.notify("Turbo Foguete ativado!")
end)
p_tools:action("Deletar Ultimo Veiculo Spawnado", function()
  limpar_spawn_anterior()
  vh.notify("Veiculo spawnado removido.")
end)

-- Unico atalho F4 abre direto o MOD GAMER BUNKER BR (F7 continua 100% livre para camera!)
vh.hotkey("F4", function()
  root:open()
end)

vh.on_unload(function()
  if own_ped then
    pcall(voltar_personagem_original)
  else
    pcall(vh.hold_saves, 0)
  end
  limpar_spawn_anterior()
end)
