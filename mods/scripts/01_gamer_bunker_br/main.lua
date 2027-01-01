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

-- ===== CONTRATOS: ASSASSINO DE ALUGUEL (VOZ NEURAL BR EMBUTIDA — 0% FPS) =====
local hitman_voz_ativa = true
pcall(function()
  if vh.store and vh.store.get then
    local sv = vh.store.get("hitman_voice", true)
    if sv ~= nil then hitman_voz_ativa = sv and true or false end
  end
end)

local hitman_audio_id = nil
local contrato_ativo = nil
local armas_cache = nil
local peds_humanos_cache = nil
local hitman_rel_group = nil

local HITMAN_CODINOMES = {
  "Carlos 'Viper'",
  "Beto 'Navalha'",
  "Marcos 'Sombra'",
  "Fabio 'Tubarao'",
  "Renato 'Fumaca'",
  "Leo 'Gatilho'",
  "Dudu 'Escorpiao'",
  "Junior 'Veneno'",
  "Thiago 'Fantasma'",
  "Bruno 'Marreta'",
}

local HITMAN_TIERS = {
  [1] = {
    titulo = "Contrato Rapido",
    valor = 1500,
    wav = "contrato_rapido.wav",
    desc = "Alvo a pe tentando fugir. Recompensa: $1.500!",
    guardas = 0,
    carro = false,
    armado = false,
    vida = 200,
    colete = 0,
    min_d = 85,
    max_d = 125,
    cor = { 46, 204, 113 },
  },
  [2] = {
    titulo = "Contrato Profissional",
    valor = 4000,
    wav = "contrato_profissional.wav",
    desc = "Alvo armado + 2 guarda-costas! Recompensa: $4.000!",
    guardas = 2,
    carro = false,
    armado = true,
    vida = 260,
    colete = 60,
    min_d = 100,
    max_d = 145,
    cor = { 241, 196, 15 },
  },
  [3] = {
    titulo = "Alvo em Fuga de Carro",
    valor = 7500,
    wav = "contrato_fuga.wav",
    desc = "Alvo fugindo de carro em Leonida! Recompensa: $7.500!",
    guardas = 0,
    carro = true,
    armado = true,
    vida = 240,
    colete = 40,
    min_d = 110,
    max_d = 160,
    cor = { 231, 76, 60 },
  },
  [4] = {
    titulo = "Chefao de Leonida",
    valor = 15000,
    wav = "contrato_chefao.wav",
    desc = "Chefao blindado + 3 escoltas armados! Recompensa: $15.000!",
    guardas = 3,
    carro = false,
    armado = true,
    vida = 420,
    colete = 100,
    min_d = 115,
    max_d = 175,
    cor = { 255, 20, 147 },
  },
}

local function patente_por_contratos(n)
  n = tonumber(n) or 0
  if n >= 20 then return "Lenda de Leonida" end
  if n >= 10 then return "Fantasma" end
  if n >= 5 then return "Profissional" end
  if n >= 2 then return "Mercenario" end
  return "Novato"
end

local function ler_stats_assassino()
  local done, earned = 0, 0
  pcall(function()
    if vh.store and vh.store.get then
      done = tonumber(vh.store.get("hitman_done", 0)) or 0
      earned = tonumber(vh.store.get("hitman_earned", 0)) or 0
    end
  end)
  return done, earned
end

local function salvar_stats_assassino(done, earned)
  pcall(function()
    if vh.store and vh.store.set then
      vh.store.set("hitman_done", done)
      vh.store.set("hitman_earned", earned)
    end
  end)
end

local function parar_voz_contratante()
  if hitman_audio_id then
    pcall(function()
      if vh.audio and vh.audio.stop then vh.audio.stop(hitman_audio_id) end
    end)
    hitman_audio_id = nil
  end
end

local function falar_contratante(wav_name, legenda)
  parar_voz_contratante()
  if hitman_voz_ativa and wav_name then
    local ok, sid, why = pcall(function()
      if vh.audio and vh.audio.play then
        return vh.audio.play("voz_" .. wav_name, { volume = 1.0 })
      end
      return nil, "no vh.audio.play"
    end)
    if ok and sid and sid ~= 0 then
      hitman_audio_id = sid
    else
      pcall(vh.log, "hitman audio FAIL: voz_" .. tostring(wav_name) .. " -> ok=" .. tostring(ok) .. " sid=" .. tostring(sid) .. " why=" .. tostring(why))
    end
  end
  if legenda and legenda ~= "" then
    pcall(function()
      if vh.hud and vh.hud.subtitle then
        vh.hud.subtitle(legenda, 6)
      end
    end)
    vh.notify(legenda)
  end
end

local function formatar_dolar(v)
  local s = tostring(math.floor(tonumber(v) or 0))
  local out = s
  while true do
    local next_s, k = string.gsub(out, "^(-?%d+)(%d%d%d)", "%1.%2")
    out = next_s
    if k == 0 then break end
  end
  return "$" .. out
end

-- Hashes reais verificados do GTA VI (extraidos do catalogo ViceMenu -> funcionam mesmo sem vicerpf.exe!)
local ARMAS_GTA6 = {
  { nome = "Klose K17 Pistol",        hash = 0x5875B5DC, cat = "pistol" },
  { nome = "Fairview Kalinga .50",    hash = 0x29EB8AE0, cat = "pistol" },
  { nome = "Deever Tech DSG SMG",     hash = 0x3B209582, cat = "smg" },
  { nome = "Fortune & Son Gorse 425", hash = 0x73C0E6BD, cat = "shotgun" },
  { nome = "Duke 556 Assault Rifle",  hash = 0x298D4E30, cat = "rifle" },
  { nome = "Kozlov KZ-59",            hash = 0x5DD5E66D, cat = "rifle" },
  { nome = "Fairview FF-50",          hash = 0xF6F083A9, cat = "sniper" },
  { nome = "Hillinger Boomer",        hash = 0x9A605B86, cat = "launcher" },
  { nome = "Frag Grenade",            hash = 0xC24E18BF, cat = "throwable" },
  { nome = "Molotov",                 hash = 0x517AB3F0, cat = "throwable" },
  { nome = "Sticky Bomb",             hash = 0x25EAE03C, cat = "throwable" },
}

local KIT_ASSASSINO_HASHES = {
  0x5875B5DC, -- Klose K17 Pistol
  0x3B209582, -- Deever Tech DSG SMG
  0x298D4E30, -- Duke 556 Assault Rifle
  0xF6F083A9, -- Fairview FF-50 (Sniper)
  0x73C0E6BD, -- Fortune & Son Gorse 425 (Shotgun)
}

local function pegar_arma_hash(preferencias)
  if not armas_cache then
    armas_cache = {}
    local ok, list = pcall(vh.weapons)
    if ok and type(list) == "table" then
      for _, w in ipairs(list) do
        local nm = string.lower(tostring(w.name or w.label or ""))
        local h = w.hash or w.key or w.id
        if h and nm ~= "" then
          armas_cache[#armas_cache + 1] = { name = nm, hash = h }
        end
      end
    end
  end
  for _, pat in ipairs(preferencias or {}) do
    for _, w in ipairs(armas_cache) do
      if string.find(w.name, pat, 1, true) then
        return w.hash
      end
    end
  end
  -- Fallback garantido com hashes reais verificados do GTA VI
  for _, pat in ipairs(preferencias or {}) do
    for _, a in ipairs(ARMAS_GTA6) do
      if string.find(string.lower(a.cat .. " " .. a.nome), pat, 1, true) then
        return a.hash
      end
    end
  end
  return ARMAS_GTA6[1].hash
end

local function dar_arma_verificada(hash, nome, pente_alongado)
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok = pcall(vh.give_weapon, me, hash)
  if ok then
    if pente_alongado then
      pcall(vh.native, "WEAPON::SET_AMMO_IN_CLIP", me, hash, 999)
      pcall(vh.native, "WEAPON::SET_PED_AMMO", me, hash, 9999)
      pcall(vh.native, "WEAPON::SET_PED_INFINITE_AMMO_CLIP", me, true)
      vh.notify("Arma c/ Pente Alongado (999): " .. tostring(nome))
    else
      pcall(vh.native, "WEAPON::SET_PED_AMMO", me, hash, 999)
      vh.notify("Arma equipada: " .. tostring(nome))
    end
  else
    vh.notify("Nao foi possivel equipar: " .. tostring(nome))
  end
end

local function ativar_pente_alongado_atual()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok_w, cur = pcall(vh.native, "WEAPON::GET_SELECTED_PED_WEAPON", me)
  if ok_w and cur and cur ~= 0 then
    pcall(vh.native, "WEAPON::SET_AMMO_IN_CLIP", me, cur, 999)
    pcall(vh.native, "WEAPON::SET_PED_AMMO", me, cur, 9999)
  end
  pcall(vh.native, "WEAPON::SET_PED_INFINITE_AMMO_CLIP", me, true)
  vh.notify("Pente Alongado (999 balas no pente) ATIVADO!")
end

local function dar_kit_assassino()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local dadas = 0
  for _, h in ipairs(KIT_ASSASSINO_HASHES) do
    local ok = pcall(vh.give_weapon, me, h)
    if ok then dadas = dadas + 1 end
  end
  pcall(vh.native, "PED::SET_PED_ARMOUR", me, 100)
  local ok_m, max_hp = pcall(vh.native, "ENTITY::GET_ENTITY_MAX_HEALTH", me)
  if ok_m and max_hp and max_hp > 0 then
    pcall(vh.native, "ENTITY::SET_ENTITY_HEALTH", me, max_hp, 0)
  end
  vh.notify("Kit Assassino equipado! (" .. tostring(dadas) .. " armas + colete 100%)")
end

local function escolher_ped_alvo(preferidos)
  for _, nm in ipairs(preferidos or {}) do
    local ok, k = pcall(vh.find_model, nm)
    if ok and k then return k end
  end
  if not peds_humanos_cache then
    peds_humanos_cache = {}
    local ok, all = pcall(vh.peds)
    if ok and type(all) == "table" then
      for _, p in ipairs(all) do
        local nm = string.lower(tostring(p.name or ""))
        if not p.addon
            and string.sub(nm, 1, 4) ~= "a_c_"
            and not (string.sub(nm, 1, 2) == "cr" and string.sub(nm, 4, 4) == "_")
            and (string.sub(nm, 1, 4) == "a_m_" or string.sub(nm, 1, 3) == "cs_" or string.sub(nm, 1, 3) == "ig_") then
          peds_humanos_cache[#peds_humanos_cache + 1] = p.key
        end
      end
    end
  end
  if #peds_humanos_cache > 0 then
    local idx = (math.floor(vh.ticks() / 37) % #peds_humanos_cache) + 1
    return peds_humanos_cache[idx]
  end
  return nil
end

local function ponto_spawn_alvo(min_d, max_d)
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return nil, 0.0 end
  local ok_c, c = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", me, false)
  if not ok_c or not c then return nil, 0.0 end
  local t = vh.ticks() or 1
  local ang = ((t * 17) % 360) * math.pi / 180.0
  local span = math.max(10, (max_d or 140) - (min_d or 90))
  local dist = (min_d or 90) + ((t * 31) % span)
  local x = c.x + math.cos(ang) * dist
  local y = c.y + math.sin(ang) * dist
  local z = c.z + 0.5
  local ok_r, hit = pcall(vh.raycast, { x = x, y = y, z = c.z + 65.0 }, { x = x, y = y, z = c.z - 65.0 })
  if ok_r and hit and hit.pos and hit.pos.z then
    z = hit.pos.z + 0.35
  end
  local heading = ((ang * 180.0 / math.pi) + 180.0) % 360.0
  return { x = x, y = y, z = z }, heading
end

local function entidade_esta_morta(ent)
  if not ent then return false end
  local ok1, dead1 = pcall(vh.native, "ENTITY::IS_ENTITY_DEAD", ent)
  if ok1 and dead1 == true then return true end
  local ok2, dead2 = pcall(vh.native, "PED::IS_PED_DEAD_OR_DYING", ent, true)
  if ok2 and dead2 == true then return true end
  local ok3, hp = pcall(vh.native, "ENTITY::GET_ENTITY_HEALTH", ent)
  if ok3 and type(hp) == "number" and hp <= 0 then return true end
  return false
end

local function distancia_3d(a, b)
  if not a or not b then return 9999.0 end
  local dx = (a.x or 0) - (b.x or 0)
  local dy = (a.y or 0) - (b.y or 0)
  local dz = (a.z or 0) - (b.z or 0)
  return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function garantir_grupo_inimigo(ped)
  if not ped then return end
  if not hitman_rel_group then
    local ok_g, g = pcall(vh.native, "PED::ADD_RELATIONSHIP_GROUP", "GBBR_HITMAN_TARGET")
    if ok_g and g then hitman_rel_group = g end
  end
  if hitman_rel_group then
    pcall(vh.native, "PED::SET_PED_RELATIONSHIP_GROUP_HASH", ped, hitman_rel_group)
  end
  pcall(vh.native, "PED::SET_PED_COMBAT_ATTRIBUTES", ped, 46, true)
  pcall(vh.native, "PED::SET_PED_COMBAT_ABILITY", ped, 2)
  pcall(vh.native, "PED::SET_PED_ACCURACY", ped, 55)
end

local function limpar_contrato(falar_cancel)
  if not contrato_ativo then
    if falar_cancel then
      vh.notify("Nenhum contrato ativo no momento.")
    end
    return
  end
  local ct = contrato_ativo
  contrato_ativo = nil
  if ct.marker then
    pcall(vh.marker_remove, ct.marker)
  end
  for _, g in ipairs(ct.guardas or {}) do
    pcall(vh.delete_entity, g)
  end
  if ct.carro then
    pcall(vh.delete_entity, ct.carro)
  end
  if ct.alvo then
    pcall(vh.delete_entity, ct.alvo)
  end
  if falar_cancel then
    falar_contratante("contrato_cancelado.wav", "Contrato cancelado! Quando pintar outro trampo a gente chama.")
  end
end

local function cancelar_contrato()
  limpar_contrato(true)
end

local function mostrar_ranking_assassino()
  local done, earned = ler_stats_assassino()
  local rank = patente_por_contratos(done)
  local msg = "Patente: " .. rank .. " | Contratos: " .. tostring(done) .. " | Lucro: " .. formatar_dolar(earned)
  if contrato_ativo then
    msg = msg .. " | Ativo: " .. contrato_ativo.nome
  end
  vh.notify(msg)
end

local function creditar_dinheiro_real(valor)
  -- Tenta creditar na conta real do personagem via API/campo se exposto; sempre contabiliza no ranking vh.store
  pcall(function()
    if vh.money_add then vh.money_add(valor) end
  end)
  pcall(function()
    if vh.add_money then vh.add_money(valor) end
  end)
end

local function iniciar_contrato(tier_id)
  local tier = HITMAN_TIERS[tier_id]
  if not tier then return end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end

  limpar_contrato(false)

  local pos, heading = ponto_spawn_alvo(tier.min_d, tier.max_d)
  if not pos then return vh.notify("Nao foi possivel gerar local do contrato agora.") end

  local alvo_key = escolher_ped_alvo({ "cs_maleek_rivers", "cs_luis", "cs_drequan", "cs_ray" })
  if not alvo_key then return vh.notify("Nenhum modelo de alvo disponivel.") end

  local nome = HITMAN_CODINOMES[((vh.ticks() or 1) + tier_id) % #HITMAN_CODINOMES + 1]
  local ok_sp, alvo = pcall(vh.spawn_ped, alvo_key, pos, heading)
  if not ok_sp or not alvo then
    return vh.notify("Falha ao spawnar o alvo do contrato. Tente novamente!")
  end

  pcall(vh.native, "ENTITY::SET_ENTITY_MAX_HEALTH", alvo, tier.vida)
  pcall(vh.native, "ENTITY::SET_ENTITY_HEALTH", alvo, tier.vida, 0)
  if tier.colete > 0 then
    pcall(vh.native, "PED::SET_PED_ARMOUR", alvo, tier.colete)
  end

  local arma_alvo = nil
  if tier.armado then
    arma_alvo = pegar_arma_hash(tier_id >= 4 and { "rifle", "carbine", "smg", "pistol" } or { "pistol", "smg" })
    if arma_alvo then pcall(vh.give_weapon, alvo, arma_alvo) end
    garantir_grupo_inimigo(alvo)
  end

  -- Tier 3: alvo foge de carro pelas ruas de Leonida
  local carro = nil
  if tier.carro then
    local ok_vk, vkey = pcall(vh.find_model, "futo")
    if not (ok_vk and vkey) then
      local _, vk2 = pcall(vh.find_model, "blista2")
      vkey = vk2
    end
    if vkey then
      local ok_car, c = pcall(vh.spawn_vehicle, vkey, { x = pos.x + 2.0, y = pos.y + 2.0, z = pos.z + 0.6 }, heading)
      if ok_car and c then
        carro = c
        pcall(vh.native, "PED::SET_PED_INTO_VEHICLE", alvo, carro, -1)
        pcall(vh.native, "TASK::TASK_VEHICLE_DRIVE_WANDER", alvo, carro, 26.0, 786603, false)
      end
    end
  end

  -- Escolta armada (Tier 2 & Tier 4)
  local guardas = {}
  if tier.guardas > 0 then
    local g_arma = pegar_arma_hash(tier_id >= 4 and { "carbine", "rifle", "smg", "pistol" } or { "pistol", "smg" })
    for i = 1, tier.guardas do
      local ang_g = (i * 2.0 * math.pi) / tier.guardas
      local gpos = { x = pos.x + math.cos(ang_g) * 3.0, y = pos.y + math.sin(ang_g) * 3.0, z = pos.z + 0.25 }
      local gkey = escolher_ped_alvo({ "cs_luis", "cs_maleek_rivers" }) or alvo_key
      local ok_g, gped = pcall(vh.spawn_ped, gkey, gpos, heading)
      if ok_g and gped then
        guardas[#guardas + 1] = gped
        pcall(vh.native, "ENTITY::SET_ENTITY_MAX_HEALTH", gped, tier_id >= 4 and 260 or 180)
        pcall(vh.native, "ENTITY::SET_ENTITY_HEALTH", gped, tier_id >= 4 and 260 or 180, 0)
        pcall(vh.native, "PED::SET_PED_ARMOUR", gped, tier_id >= 4 and 75 or 25)
        if g_arma then pcall(vh.give_weapon, gped, g_arma) end
        garantir_grupo_inimigo(gped)
      end
    end
  end

  -- Marcador / Blip seguindo o alvo no radar
  local marker = nil
  local marker_is_entity = false
  local ok_m1, m1 = pcall(vh.marker_add_for, alvo, "objective")
  if ok_m1 and m1 then
    marker = m1
    marker_is_entity = true
  else
    local ok_m2, m2 = pcall(vh.marker_add, pos, "objective")
    if ok_m2 and m2 then marker = m2 end
  end
  if marker then
    pcall(vh.marker_name, marker, "ALVO: " .. nome)
    pcall(vh.marker_colour, marker, tier.cor[1], tier.cor[2], tier.cor[3], 255)
  end

  contrato_ativo = {
    tier_id = tier_id,
    tier = tier,
    nome = nome,
    alvo = alvo,
    carro = carro,
    guardas = guardas,
    marker = marker,
    marker_is_entity = marker_is_entity,
    avisou_perto = false,
    avisou_fuga = false,
    iniciou_combate = false,
  }

  falar_contratante(tier.wav, tier.titulo .. ": " .. nome .. " — " .. tier.desc)
end

-- Monitor leve de 500 ms (zero custo quando nao ha contrato ativo!)
vh.every(500, function()
  local ct = contrato_ativo
  if not ct then return end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end

  if entidade_esta_morta(ct.alvo) then
    contrato_ativo = nil
    if ct.marker then pcall(vh.marker_remove, ct.marker) end
    local done, earned = ler_stats_assassino()
    local old_rank = patente_por_contratos(done)
    done = done + 1
    earned = earned + ct.tier.valor
    local new_rank = patente_por_contratos(done)
    salvar_stats_assassino(done, earned)
    creditar_dinheiro_real(ct.tier.valor)

    falar_contratante(
      "contrato_concluido.wav",
      "CONTRATO CONCLUIDO! " .. ct.nome .. " eliminado! +" .. formatar_dolar(ct.tier.valor) .. " | Total: " .. formatar_dolar(earned)
    )
    if new_rank ~= old_rank then
      vh.after(4500, function()
        falar_contratante("patente_up.wav", "PATENTE NOVA: " .. new_rank .. "! Voce subiu no submundo de Leonida!")
      end)
    end
    local old_guards = ct.guardas or {}
    local old_car = ct.carro
    local old_alvo = ct.alvo
    vh.after(15000, function()
      for _, g in ipairs(old_guards) do pcall(vh.delete_entity, g) end
      if old_car then pcall(vh.delete_entity, old_car) end
      if old_alvo then pcall(vh.delete_entity, old_alvo) end
    end)
    return
  end

  local ok_mc, mc = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", me, false)
  local ok_tc, tc = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", ct.alvo, false)
  if not (ok_mc and mc and ok_tc and tc) then return end

  if ct.marker and not ct.marker_is_entity then
    pcall(vh.marker_move, ct.marker, tc)
  end

  local dist = distancia_3d(mc, tc)
  if dist < 55.0 and not ct.avisou_perto then
    ct.avisou_perto = true
    falar_contratante("alvo_perto.wav", "Perto de " .. ct.nome .. " (" .. tostring(math.floor(dist)) .. "m)! Finaliza o servico!")
    if not ct.iniciou_combate then
      ct.iniciou_combate = true
      if ct.tier.armado and not ct.tier.carro then
        pcall(vh.native, "TASK::TASK_COMBAT_PED", ct.alvo, me, 0, 16, 0, 0)
      elseif not ct.tier.carro then
        pcall(vh.native, "TASK::TASK_FLEE_PED", ct.alvo, me, 0, 0)
      end
      for _, g in ipairs(ct.guardas or {}) do
        if not entidade_esta_morta(g) then
          pcall(vh.native, "TASK::TASK_COMBAT_PED", g, me, 0, 16, 0, 0)
        end
      end
    end
  end

  if dist < 35.0 and not ct.avisou_fuga and (ct.tier_id == 1 or ct.tier_id == 3) then
    ct.avisou_fuga = true
    falar_contratante("alvo_fugindo.wav", ct.nome .. " te viu e meteu o pe! Nao deixa escapar!")
    if ct.tier_id == 1 then
      pcall(vh.native, "TASK::TASK_FLEE_PED", ct.alvo, me, 0, 0)
    end
  end

  if dist > 450.0 then
    contrato_ativo = nil
    if ct.marker then pcall(vh.marker_remove, ct.marker) end
    for _, g in ipairs(ct.guardas or {}) do pcall(vh.delete_entity, g) end
    if ct.carro then pcall(vh.delete_entity, ct.carro) end
    if ct.alvo then pcall(vh.delete_entity, ct.alvo) end
    falar_contratante("alvo_escapou.wav", ct.nome .. " fugiu do radar! Puxe outro contrato no F4.")
  end
end)

-- ===== MOD: TRABALHO DE UBER / MOTORISTA DE APP (GAMER BUNKER BR) =====
local uber_corrida = nil
local UBER_TIERS = {
  { id = 1, nome = "UberX (Curta)",       valor = 350,  min_dest = 220, max_dest = 420, cor = { 0, 245, 212 } },
  { id = 2, nome = "Uber Comfort (Media)",valor = 850,  min_dest = 450, max_dest = 780, cor = { 255, 20, 147 } },
  { id = 3, nome = "Uber VIP (Longa)",    valor = 1800, min_dest = 800, max_dest = 1350,cor = { 255, 196, 61 } },
}
local UBER_NOMES = {
  "Lucas Silva", "Mariana Costa", "Joao Pedro", "Camila Rocha",
  "Rafael Mendes", "Beatriz Lima", "Gabriel Souza", "Larissa Alves",
}

local function ler_stats_uber()
  local rides, earned = 0, 0
  pcall(function()
    if vh.store and vh.store.get then
      rides = tonumber(vh.store.get("uber_rides", 0)) or 0
      earned = tonumber(vh.store.get("uber_earned", 0)) or 0
    end
  end)
  return rides, earned
end

local function salvar_stats_uber(rides, earned)
  pcall(function()
    if vh.store and vh.store.set then
      vh.store.set("uber_rides", rides)
      vh.store.set("uber_earned", earned)
    end
  end)
end

local function limpar_uber(avisar)
  if not uber_corrida then
    if avisar then vh.notify("Nenhuma corrida de Uber ativa.") end
    return
  end
  local u = uber_corrida
  uber_corrida = nil
  if u.marker then pcall(vh.marker_remove, u.marker) end
  if u.pass then pcall(vh.delete_entity, u.pass) end
  if avisar then vh.notify("Corrida Uber cancelada.") end
end

local function iniciar_uber(tier_id)
  local tier = UBER_TIERS[tier_id] or UBER_TIERS[1]
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end

  local ok_in, in_veh = pcall(vh.native, "PED::IS_PED_IN_ANY_VEHICLE", me, false)
  if not (ok_in and in_veh) then
    return vh.notify("Entre em um carro (ou spawne o Fiat Uno) para trabalhar de Uber!")
  end
  local ok_v, veh = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_IN", me, false)
  if not (ok_v and veh and veh ~= 0) then
    return vh.notify("Veiculo nao detectado! Entre no carro primeiro.")
  end

  limpar_uber(false)

  local pos_p, head_p = ponto_spawn_alvo(40, 85)
  if not pos_p then return vh.notify("Nao foi possivel chamar passageiro aqui. Tente na rua!") end

  local pass_key = escolher_ped_alvo({ "cs_mandy", "cs_linda", "cs_luis", "cs_drequan", "cs_maleek_rivers" })
  if not pass_key then return vh.notify("Nenhum modelo de passageiro disponivel.") end

  local ok_sp, pass = pcall(vh.spawn_ped, pass_key, pos_p, head_p)
  if not (ok_sp and pass) then
    return vh.notify("Falha ao chamar passageiro. Tente novamente!")
  end

  pcall(vh.native, "PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", pass, true)
  pcall(vh.native, "ENTITY::SET_ENTITY_INVINCIBLE", pass, true)

  local dest, _ = ponto_spawn_alvo(tier.min_dest, tier.max_dest)
  if not dest then
    dest = { x = pos_p.x + 300.0, y = pos_p.y + 220.0, z = pos_p.z }
  end

  local pname = UBER_NOMES[((vh.ticks() or 1) + tier_id) % #UBER_NOMES + 1]
  local marker = nil
  local ok_m1, m1 = pcall(vh.marker_add_for, pass, "objective")
  if ok_m1 and m1 then
    marker = m1
  else
    local ok_m2, m2 = pcall(vh.marker_add, pos_p, "objective")
    if ok_m2 and m2 then marker = m2 end
  end
  if marker then
    pcall(vh.marker_name, marker, "UBER: " .. pname)
    pcall(vh.marker_colour, marker, tier.cor[1], tier.cor[2], tier.cor[3], 255)
  end
  pcall(vh.native, "HUD::SET_NEW_WAYPOINT", pos_p.x, pos_p.y)

  uber_corrida = {
    tier = tier,
    nome = pname,
    pass = pass,
    veh = veh,
    pos_p = pos_p,
    dest = dest,
    marker = marker,
    stage = "pickup",
  }
  vh.notify(tier.nome .. ": " .. pname .. " chamou! Va ate o pino no GPS (" .. formatar_dolar(tier.valor) .. ").")
end

vh.every(450, function()
  local u = uber_corrida
  if not u then return end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  local ok_mc, mc = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", me, false)
  if not (ok_mc and mc) then return end

  if u.stage == "pickup" then
    local ok_pc, pc = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", u.pass, false)
    if not (ok_pc and pc) then return end
    if distancia_3d(mc, pc) <= 13.0 then
      local ok_v, cur_veh = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_IN", me, false)
      local veh = (ok_v and cur_veh and cur_veh ~= 0) and cur_veh or u.veh
      u.veh = veh
      pcall(vh.native, "PED::SET_PED_INTO_VEHICLE", u.pass, veh, 0)
      u.stage = "dropoff"
      if u.marker then pcall(vh.marker_remove, u.marker) end
      local ok_m, m = pcall(vh.marker_add, u.dest, "objective")
      u.marker = ok_m and m or nil
      if u.marker then
        pcall(vh.marker_name, u.marker, "DESTINO UBER")
        pcall(vh.marker_colour, u.marker, 46, 204, 113, 255)
      end
      pcall(vh.native, "HUD::SET_NEW_WAYPOINT", u.dest.x, u.dest.y)
      local dist_m = math.floor(distancia_3d(mc, u.dest))
      vh.notify(u.nome .. " entrou no carro! Leve ao destino no GPS (" .. tostring(dist_m) .. "m).")
    end
  elseif u.stage == "dropoff" then
    if distancia_3d(mc, u.dest) <= 16.0 then
      local pass_ref = u.pass
      local veh_ref = u.veh
      local valor = u.tier.valor
      local nome_p = u.nome
      if u.marker then pcall(vh.marker_remove, u.marker) end
      uber_corrida = nil

      pcall(vh.native, "TASK::TASK_LEAVE_VEHICLE", pass_ref, veh_ref, 0)
      pcall(vh.native, "TASK::TASK_WANDER_STANDARD", pass_ref, 10.0, 10)
      local rides, earned = ler_stats_uber()
      rides = rides + 1
      earned = earned + valor
      salvar_stats_uber(rides, earned)
      creditar_dinheiro_real(valor)
      vh.notify("CORRIDA UBER CONCLUIDA! " .. nome_p .. " deu 5 estrelas! +" .. formatar_dolar(valor) .. " | Total: " .. formatar_dolar(earned))
      vh.after(10000, function()
        pcall(vh.delete_entity, pass_ref)
      end)
    end
  end
end)

-- ===== MONTAGEM DO MENU MOD GAMER BUNKER BR + HUB VISUAL NEON (F4) =====
local ok_hub, hub = pcall(require, "ui_hub")
if not ok_hub then hub = nil end

local vm_open = false
local last_f4_tick = 0

local function voltar_ao_hub_visual()
  pcall(function()
    if vh.close then
      vh.close()
    elseif vh.back then
      vh.back()
    end
  end)
  if hub then
    vh.after(140, function()
      if not vm_open then
        hub.open()
      end
    end)
  end
end

local function add_voltar_hub(page)
  page:action("<< Voltar ao Menu Visual (F4)", voltar_ao_hub_visual)
end

local function abrir_busca_personagem()
  vh.ask_text("Digite parte do nome (ex: mandy, bear, cat, dog, whale, police)", "mandy", function(txt)
    if not txt or txt == "" then return end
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
end

local root = vh.page("MOD GAMER BUNKER BR")
local p_hitman = vh.page("Assassino de Aluguel")
local p_carros_hub = vh.page("Carros & Fiat Uno")
local p_animais_hub = vh.page("Animais (Sem Loop)")
local p_armas_policia = vh.page("Armas & Policia")
local p_arsenal = vh.page("Arsenal de Armas GTA VI")
local p_policia = vh.page("Policia & Nivel de Procurado")
local p_spotify = vh.page("Radio Spotify / Musica")
local p_uno = vh.page("Fiat Uno c/ Escada")
local p_garagem = vh.page("Garagem Organizada (325)")
local p_ped = vh.page("Personagem Fixo")
local p_roupas = vh.page("Roupas & Visual")
local p_tools = vh.page("Ferramentas do Veiculo")

root:info("MODS  •  F4 abre Hub Visual  •  Zero perda FPS")
if hub then
  root:action("Abrir Menu Visual Neon (F4)", voltar_ao_hub_visual)
end
root:action("LIMPAR POLICIA (Estrelas + Heat)", function()
  limpar_procurado_total(false)
end)
root:link("Assassino de Aluguel (Voz BR)", p_hitman)
root:link("Carros & Fiat Uno", p_carros_hub)
root:link("Animais (261 Sem Loop)", p_animais_hub)
root:link("Personagem Fixo (2.714 Sem Loop)", p_ped)
root:link("Radio Spotify / Musica", p_spotify)
root:link("Armas & Policia", p_armas_policia)
root:link("Roupas & Visual do Personagem", p_roupas)
root:action("Cheats Extras (Deus, Armas, Clima...)", function()
  vh.back()
end)

-- Submenu: Assassino de Aluguel (Voz Neural BR Embutida)
add_voltar_hub(p_hitman)
p_hitman:info("Contratos c/ Voz Neural BR (0% FPS)")
p_hitman:action("Contrato Rapido ($1.500)", function() iniciar_contrato(1) end)
p_hitman:action("Profissional + Escolta ($4.000)", function() iniciar_contrato(2) end)
p_hitman:action("Alvo em Fuga de Carro ($7.500)", function() iniciar_contrato(3) end)
p_hitman:action("Chefao de Leonida ($15.000)", function() iniciar_contrato(4) end)
p_hitman:action("Kit Assassino (5 Armas + Colete)", dar_kit_assassino)
p_hitman:toggle("Vozes Neurais BR", hitman_voz_ativa, function(on)
  hitman_voz_ativa = on
  pcall(function()
    if vh.store and vh.store.set then vh.store.set("hitman_voice", on) end
  end)
  if not on then parar_voz_contratante() end
  vh.notify(on and "Vozes Neurais BR ativadas!" or "Vozes Neurais BR silenciadas.")
end)
p_hitman:action("Testar Voz do Contratante", function()
  falar_contratante("contrato_rapido.wav", "Teste de radio do contratante Gamer Bunker BR!")
end)
p_hitman:action("Ver Meu Ranking & Lucro", mostrar_ranking_assassino)
p_hitman:action("Cancelar Contrato Atual", cancelar_contrato)

-- Submenu: Armas & Policia (Card 9)
add_voltar_hub(p_armas_policia)
p_armas_policia:info("Armas verificadas + Controle policial")
p_armas_policia:action("LIMPAR POLICIA TOTAL (Zerar Tudo)", function()
  limpar_procurado_total(false)
end)
p_armas_policia:action("Kit Assassino Completo (5 Armas + Colete)", dar_kit_assassino)
p_armas_policia:link("Arsenal de Armas GTA VI (11)", p_arsenal)
p_armas_policia:link("Policia & Nivel de Procurado", p_policia)
p_armas_policia:action("Cheats Extras (Deus, Clima, Mundo...)", function()
  vh.back()
end)

p_arsenal:info("11 armas reais verificadas do GTA VI")
for _, a in ipairs(ARMAS_GTA6) do
  local ah, an = a.hash, a.nome
  p_arsenal:action(an, function()
    dar_arma_verificada(ah, an)
  end)
end

-- Submenu: Radio Spotify / Musica
add_voltar_hub(p_spotify)
p_spotify:info("Spotify App, Web e YT Music")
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
p_spotify:toggle("Auto-Mutar Radio do Carro", spotify_auto_mute, function(on)
  spotify_auto_mute = on
  vh.notify(on and "Radio do carro sera silenciada ao usar Spotify!" or "Auto-silenciar radio do carro desativado.")
end)
p_spotify:action("Silenciar Radio do Carro Agora", function()
  silenciar_radio_carro(true)
  vh.notify("Radio original do carro silenciada!")
end)
p_spotify:action("Restaurar Radio do Carro", function()
  silenciar_radio_carro(false)
  vh.notify("Radio original do carro restaurada!")
end)
p_spotify:action("Abrir Spotify Web", function()
  enviar_cmd_spotify("open_web", "Abrindo open.spotify.com no navegador...")
end)

-- Submenu: Policia & Nivel de Procurado
p_policia:info("Limpa estrelas, Heat vermelho e busca!")
p_policia:action("LIMPAR POLICIA TOTAL (Zerar Tudo)", function()
  limpar_procurado_total(false)
end)
p_policia:toggle("Nunca Procurado", nunca_procurado, function(on)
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

-- Submenu: Carros & Fiat Uno (Card 2)
add_voltar_hub(p_carros_hub)
p_carros_hub:info("Fiat Uno c/ Escada + 325 Veiculos")
p_carros_hub:link("Fiat Uno de Firma c/ Escada", p_uno)
p_carros_hub:link("Garagem Organizada (325)", p_garagem)
p_carros_hub:link("Ferramentas do Veiculo", p_tools)

-- Submenu: Garagem Organizada
local sub_motos = nil
local sub_helis = nil
p_garagem:info("Carros em Carros, Onibus em Onibus, Motos em Motos")
for _, cat in ipairs(CATEGORIAS) do
  local sub = vh.page(cat.nome .. " (" .. #cat.modelos .. ")")
  if string.find(cat.nome, "Motos", 1, true) then
    sub_motos = sub
    add_voltar_hub(sub)
  elseif string.find(cat.nome, "Avioes", 1, true) then
    sub_helis = sub
    add_voltar_hub(sub)
  end
  for _, mname in ipairs(cat.modelos) do
    sub:action(mname, function()
      local c = spawnar_veiculo(mname, nil, "BUNKERBR", false, nil)
      if c then vh.notify("Spawnado: " .. mname) end
    end)
  end
  p_garagem:link(cat.nome .. " (" .. #cat.modelos .. ")", sub)
end

-- Submenu: Personagem Fixo (TODOS OS 2.714 DO JOGO — SEM LOOP DE 60s!)
add_voltar_hub(p_ped)
p_ped:info("Autosave pausado (nao volta sozinho!)")
p_ped:info("Volte ao original para salvar o jogo")
p_ped:action("VOLTAR AO ORIGINAL (Salvar)", voltar_personagem_original)
p_ped:link("Roupas & Visual do Personagem", p_roupas)
p_ped:action("Virar MANDY (Fixa - Sem Loop)", function()
  virar_personagem_fixo(vh.find_model("cs_mandy"), "Mandy")
end)
p_ped:action("Virar LINDA (Fixa - Sem Loop)", function()
  virar_personagem_fixo(vh.find_model("cs_linda"), "Linda")
end)
p_ped:action("Virar LUIS (Fixa - Sem Loop)", function()
  virar_personagem_fixo(vh.find_model("cs_luis"), "Luis")
end)
p_ped:action("Virar MALEEK RIVERS (Fixo)", function()
  virar_personagem_fixo(vh.find_model("cs_maleek_rivers"), "Maleek Rivers")
end)
p_ped:action("Buscar Personagem/Animal por Nome...", abrir_busca_personagem)

-- Categorias automaticas de TODOS os 2.714 peds do GTA VI (SEM LOOP!)
local PED_CATS = {
  { titulo = "Historia & Principais",     itens = {} },
  { titulo = "Animais (Urso, Gato, Cao)", itens = {} },
  { titulo = "Especiais & Gangues",       itens = {} },
  { titulo = "Policia & Militar",         itens = {} },
  { titulo = "Praia, Festa & Esporte",    itens = {} },
  { titulo = "Civis Femininos",           itens = {} },
  { titulo = "Civis Masculinos",          itens = {} },
  { titulo = "Outros & Add-ons",          itens = {} },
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

-- Submenu: Animais Hub (Card 5 — todos os animais + habilidades + voltar ao original)
add_voltar_hub(p_animais_hub)
p_animais_hub:info("Vire qualquer animal de Leonida (Sem Loop!)")
p_animais_hub:action("VOLTAR AO ORIGINAL (Salvar)", voltar_personagem_original)
p_animais_hub:link("Habilidades de Animal (Pular / Voar)", p_anim)
for _, p in ipairs(PED_CATS[2].itens) do
  local lbl = p.shown or p.name
  local pkey = p.key
  p_animais_hub:action(lbl, function()
    virar_personagem_fixo(pkey, lbl)
  end)
end

-- Submenu: Roupas & Visual
p_roupas:info("Roupas completas: use o Guarda-Roupa!")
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

-- ===== CHEATS, JOGADOR, VEICULO, CLIMA, HORARIO, GRAVIDADE & TELEPORTE (LITE 0% QUANDO OFF!) =====
local god_mode = false
local stamina_inf = false
local no_ragdoll = false
local fast_run = false
local super_jump = false
local ped_invisible = false
local police_ignore = false
local everyone_ignore = false
local veh_god = false
local veh_autorepair = false
local veh_invisible = false
local veh_bulletproof_tyres = false
local inf_ammo = false
local clima_congelado = false
local clock_frozen = false
local game_speed = 1.0
local gravidade_nivel = 0
local last_jump_tick = 0

local function curar_tudo()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok_m, max_hp = pcall(vh.native, "ENTITY::GET_ENTITY_MAX_HEALTH", me)
  if ok_m and max_hp and max_hp > 0 then
    pcall(vh.native, "ENTITY::SET_ENTITY_HEALTH", me, max_hp, 0)
  end
  pcall(vh.native, "PED::SET_PED_ARMOUR", me, 100)
  pcall(vh.native, "PED::CLEAR_PED_ENV_DIRT", me)
  pcall(vh.native, "PED::_RESTORE_PED_STAMINA", me, 100.0)
  vh.notify("Vida, Colete 100% e Stamina restaurados!")
end

local function recarregar_municao_atual()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  pcall(vh.native, "WEAPON::_REFILL_AMMO_IN_CURRENT_PED_WEAPON", me)
  vh.notify("Municao recarregada!")
end

local function definir_clima(nome_clima, rotulo)
  local h = vh.joaat(nome_clima)
  local ok = pcall(vh.native, "MISC::SET_WEATHER_TYPE", h, true, true, true, 0.0, false, false)
  if not ok then
    pcall(vh.native, "MISC::VI_SET_WEATHER_TYPE_AND_RELEASE", h, 0.0, 0.0)
  end
  vh.notify("Clima: " .. tostring(rotulo))
end

local function restaurar_clima_normal()
  clima_congelado = false
  pcall(vh.native, "MISC::_SET_WEATHER_TYPE_FROZEN", false)
  pcall(vh.native, "MISC::CLEAR_WEATHER_TYPE_PERSIST")
  pcall(vh.native, "MISC::CLEAR_OVERRIDE_WEATHER")
  vh.notify("Clima voltou ao normal!")
end

local function definir_hora(h, m)
  pcall(vh.native, "CLOCK::SET_CLOCK_TIME", h, m, 0, false)
  vh.notify(string.format("Horario: %02d:%02d", h, m))
end

local function somar_horas(n)
  local ok_h, h = pcall(vh.native, "CLOCK::GET_CLOCK_HOURS")
  local ok_m, m = pcall(vh.native, "CLOCK::GET_CLOCK_MINUTES")
  local nh = (((ok_h and h or 12) + n) % 24 + 24) % 24
  definir_hora(nh, ok_m and m or 0)
end

local function definir_velocidade_jogo(s)
  game_speed = s
  pcall(vh.native, "MISC::SET_TIME_SCALE", s)
  vh.notify(string.format("Velocidade do jogo: %.2fx", s))
end

local function definir_gravidade(lvl, rotulo)
  gravidade_nivel = lvl
  pcall(vh.native, "MISC::SET_GRAVITY_LEVEL", lvl)
  vh.notify("Gravidade: " .. tostring(rotulo))
end

local function teleportar_waypoint()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok_a, active = pcall(vh.native, "HUD::IS_WAYPOINT_ACTIVE")
  if not (ok_a and active) then
    return vh.notify("Coloque um marcador (waypoint) no mapa primeiro!")
  end
  local ok_c, wp = pcall(vh.native, "MAP::_GET_WAYPOINT_COORDS")
  if not (ok_c and wp and wp.x and wp.y) then
    return vh.notify("Nao foi possivel ler o marcador do mapa!")
  end
  local z = (wp.z and wp.z > 1.0) and wp.z or 45.0
  local ok_r, hit = pcall(vh.raycast, { x = wp.x, y = wp.y, z = 450.0 }, { x = wp.x, y = wp.y, z = -100.0 })
  if ok_r and hit and hit.pos and hit.pos.z then
    z = hit.pos.z + 1.2
  end
  local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
  local ent = (ok_v and car) and car or me
  pcall(vh.native, "ENTITY::SET_ENTITY_COORDS", ent, { x = wp.x, y = wp.y, z = z }, false, false, false, false, -1.0)
  vh.notify("Teleportado para o marcador!")
end

local function teleportar_offset(dx, dy, dz, aviso)
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
  local ent = (ok_v and car) and car or me
  local ok_d, dst = pcall(vh.native, "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", ent, { x = dx, y = dy, z = dz })
  if ok_d and dst then
    pcall(vh.native, "ENTITY::SET_ENTITY_COORDS", ent, dst, false, false, false, false, -1.0)
    if aviso then vh.notify(aviso) end
  end
end

local function teleportar_coord(x, y, z, nome)
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
  local ent = (ok_v and car) and car or me
  pcall(vh.native, "ENTITY::SET_ENTITY_COORDS", ent, { x = x, y = y, z = z }, false, false, false, false, -1.0)
  vh.notify("Teleportado: " .. tostring(nome))
end

-- ===== v5.5 ARMAS ESPECIAIS, CARRO TURBO, TRABALHOS EXTRAS & IMPORTADOR =====
local explosive_ammo = false
local fire_ammo = false
local explosive_melee = false
local gravity_shots = false
local car_jump = false
local last_car_jump_tick = 0
local car_drift = false
local car_neon_idx = 0
local car_motor_mult = 1

local function aplicar_motor_turbo(mult)
  car_motor_mult = mult
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
  if not (ok_v and car) then return vh.notify("Entre em um veiculo primeiro!") end
  local boost = mult == 4 and 60.0 or (mult == 2 and 30.0 or 0.0)
  pcall(vh.native, "VEHICLE::MODIFY_VEHICLE_TOP_SPEED", car, boost)
  pcall(vh.native, "VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", car, mult * 1.0)
  vh.notify("Motor Turbo: " .. tostring(mult) .. "x aplicado!")
end

local NEON_CORES = {
  { nome = "OFF",            r = 0,   g = 0,   b = 0 },
  { nome = "Rosa Choque",    r = 255, g = 20,  b = 147 },
  { nome = "Laranja Neon",   r = 255, g = 115, b = 0 },
  { nome = "Ciano Turbo",    r = 0,   g = 245, b = 212 },
}

local function alternar_neon_carro()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
  if not (ok_v and car) then return vh.notify("Entre em um veiculo primeiro!") end
  car_neon_idx = (car_neon_idx % #NEON_CORES) + 1
  local nc = NEON_CORES[car_neon_idx]
  local on = nc.nome ~= "OFF"
  for s = 0, 3 do
    pcall(vh.native, "VEHICLE::_SET_VEHICLE_NEON_LIGHT_ENABLED", car, s, on)
  end
  if on then
    pcall(vh.native, "VEHICLE::_SET_VEHICLE_NEON_LIGHTS_COLOUR", car, nc.r, nc.g, nc.b)
  end
  vh.notify("Neon do Carro: " .. nc.nome)
end

-- Trabalhos Extras: Cacador de Fuga (Policia) + Entrega Expressa de Moto
local fuga_ativa = nil
local entrega_ativa = nil

local function limpar_fuga(avisar)
  if not fuga_ativa then
    if avisar then vh.notify("Nenhuma perseguicao policial ativa.") end
    return
  end
  local f = fuga_ativa
  fuga_ativa = nil
  if f.marker then pcall(vh.marker_remove, f.marker) end
  if f.carro then pcall(vh.delete_entity, f.carro) end
  if f.alvo then pcall(vh.delete_entity, f.alvo) end
  if avisar then vh.notify("Perseguicao cancelada.") end
end

local function iniciar_cacador_fuga()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  limpar_fuga(false)
  local pos, head = ponto_spawn_alvo(75, 130)
  if not pos then return vh.notify("Va para uma rua aberta para iniciar!") end
  local akey = escolher_ped_alvo({ "cs_maleek_rivers", "cs_luis", "cs_drequan" })
  local ok_v, vkey = pcall(vh.find_model, "comet")
  if not (ok_v and vkey) then local _, vk2 = pcall(vh.find_model, "futo"); vkey = vk2 end
  if not (akey and vkey) then return vh.notify("Falha ao preparar perseguicao.") end
  local ok_c, car = pcall(vh.spawn_vehicle, vkey, pos, head)
  local ok_p, ped = pcall(vh.spawn_ped, akey, { x = pos.x + 1.5, y = pos.y, z = pos.z + 0.3 }, head)
  if not (ok_c and car and ok_p and ped) then return vh.notify("Tente novamente em outra rua!") end
  pcall(vh.native, "PED::SET_PED_INTO_VEHICLE", ped, car, -1)
  pcall(vh.native, "TASK::TASK_VEHICLE_DRIVE_WANDER", ped, car, 35.0, 786603, false)
  local m = nil
  local ok_m, m1 = pcall(vh.marker_add_for, ped, "objective")
  if ok_m and m1 then
    m = m1
    pcall(vh.marker_name, m, "FUGITIVO ($1.200)")
    pcall(vh.marker_colour, m, 255, 60, 60, 255)
  end
  fuga_ativa = { alvo = ped, carro = car, marker = m }
  vh.notify("CACADOR DE FUGA: Suspeito em alta velocidade! Intercepte ou elimine ($1.200)!")
end

local function limpar_entrega(avisar)
  if not entrega_ativa then
    if avisar then vh.notify("Nenhuma entrega ativa.") end
    return
  end
  local e = entrega_ativa
  entrega_ativa = nil
  if e.marker then pcall(vh.marker_remove, e.marker) end
  if avisar then vh.notify("Entrega cancelada.") end
end

local function iniciar_entrega_moto()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return vh.notify("Aguarde o jogo carregar!") end
  limpar_entrega(false)
  if not in_vehicle(me) then
    local _, bkey = pcall(vh.find_model, "bati")
    if not bkey then _, bkey = pcall(vh.find_model, "akuma") end
    if bkey then
      local ok_mc, mc = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", me, false)
      local hd = pcall(vh.native, "ENTITY::GET_ENTITY_HEADING", me) or 0.0
      if ok_mc and mc then
        local ok_sp, bike = pcall(vh.spawn_vehicle, bkey, { x = mc.x + 2.2, y = mc.y + 1.5, z = mc.z + 0.4 }, hd)
        if ok_sp and bike then pcall(vh.native, "PED::SET_PED_INTO_VEHICLE", me, bike, -1) end
      end
    end
  end
  local dest, _ = ponto_spawn_alvo(260, 520)
  if not dest then return vh.notify("Nao foi possivel gerar destino agora.") end
  local m = nil
  local ok_m, m1 = pcall(vh.marker_add, dest, "objective")
  if ok_m and m1 then
    m = m1
    pcall(vh.marker_name, m, "ENTREGA EXPRESS ($650)")
    pcall(vh.marker_colour, m, 255, 115, 0, 255)
  end
  pcall(vh.native, "HUD::SET_NEW_WAYPOINT", dest.x, dest.y)
  entrega_ativa = { dest = dest, marker = m }
  vh.notify("ENTREGA EXPRESSA: Leve o pacote ate o pino laranja no GPS ($650)!")
end

vh.every(500, function()
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  if fuga_ativa then
    local f = fuga_ativa
    if entidade_esta_morta(f.alvo) then
      fuga_ativa = nil
      if f.marker then pcall(vh.marker_remove, f.marker) end
      creditar_dinheiro_real(1200)
      vh.notify("FUGITIVO CAPTURADO! Recompensa: +$1.200!")
      local oc, oa = f.carro, f.alvo
      vh.after(12000, function()
        if oc then pcall(vh.delete_entity, oc) end
        if oa then pcall(vh.delete_entity, oa) end
      end)
    end
  end
  if entrega_ativa then
    local e = entrega_ativa
    local ok_mc, mc = pcall(vh.native, "ENTITY::GET_ENTITY_COORDS", me, false)
    if ok_mc and mc and distancia_3d(mc, e.dest) <= 15.0 then
      entrega_ativa = nil
      if e.marker then pcall(vh.marker_remove, e.marker) end
      creditar_dinheiro_real(650)
      vh.notify("ENTREGA CONCLUIDA! Voce ganhou +$650!")
    end
  end
end)

local function carregar_mods_extras_importados()
  local out = {}
  local ok_r, raw = pcall(vh.read_file, "addons.lua")
  if ok_r and type(raw) == "string" and raw ~= "" then
    local fn, err = load(raw, "addons.lua")
    if fn then
      local ok_run, res = pcall(fn)
      if ok_run and type(res) == "table" then
        for _, it in ipairs(res) do
          if type(it) == "table" and it.label and it.on_select then
            out[#out + 1] = it
          end
        end
      end
    else
      out[#out + 1] = { label = "Erro addons.lua", tag = "ERRO", desc = tostring(err), on_select = function() vh.notify("Erro em addons.lua") end }
    end
  end
  if #out == 0 then
    out[#out + 1] = {
      label = "Como Importar Mods",
      tag = "ADDONS",
      color = 0xFF7300FF,
      desc = "Coloque mods Lua em mods/scripts/ ou crie addons.lua e aperte Insert!",
      action_label = "Ver Ajuda  >",
      on_select = function()
        vh.notify("Coloque pastas em engine/amd/mods/scripts/ ou crie addons.lua e aperte Insert!")
      end,
    }
  end
  return out
end

-- Loop leve 500ms: ZERO custo quando nenhum toggle estiver ativado!
vh.every(500, function()
  if not (god_mode or stamina_inf or no_ragdoll or fast_run or ped_invisible
      or police_ignore or everyone_ignore or veh_god or veh_autorepair
      or veh_invisible or veh_bulletproof_tyres or inf_ammo) then
    return
  end
  local me = vh.native("PLAYER::PLAYER_PED_ID")
  if not me then return end
  if god_mode then pcall(vh.native, "ENTITY::SET_ENTITY_INVINCIBLE", me, true) end
  if stamina_inf then pcall(vh.native, "PED::_RESTORE_PED_STAMINA", me, 100.0) end
  if no_ragdoll then pcall(vh.native, "PED::SET_PED_CAN_RAGDOLL", me, false) end
  if fast_run then pcall(vh.native, "PED::SET_PED_MOVE_RATE_OVERRIDE", me, 1.45) end
  if ped_invisible then pcall(vh.native, "ENTITY::SET_ENTITY_VISIBLE", me, false) end
  if police_ignore then pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, true) end
  if everyone_ignore then pcall(vh.native, "PLAYER::SET_EVERYONE_IGNORE_PLAYER", me, true) end
  if inf_ammo then
    pcall(vh.native, "WEAPON::VI_SET_PED_INFINITE_AMMO_ALL_WEAPONS", me, true)
    pcall(vh.native, "WEAPON::SET_PED_INFINITE_AMMO_CLIP", me, true)
  end
  if veh_god or veh_autorepair or veh_invisible or veh_bulletproof_tyres then
    local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
    if ok_v and car then
      if veh_god then pcall(vh.native, "ENTITY::SET_ENTITY_INVINCIBLE", car, true) end
      if veh_autorepair then
        pcall(vh.native, "VEHICLE::SET_VEHICLE_FIXED", car)
        pcall(vh.native, "VEHICLE::SET_VEHICLE_DIRT_LEVEL", car, 0.0)
      end
      if veh_invisible then pcall(vh.native, "ENTITY::SET_ENTITY_VISIBLE", car, false) end
      if veh_bulletproof_tyres then pcall(vh.native, "VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", car, false) end
    end
  end
end)

-- Frame hook ultra-leve: retorna na linha 1 se nenhum mod por-frame estiver ativo!
vh.on_frame(function()
  if not (super_jump or clock_frozen or game_speed ~= 1.0 or explosive_ammo or fire_ammo or explosive_melee or gravity_shots or car_jump) then return end
  if clock_frozen then pcall(vh.native, "CLOCK::PAUSE_CLOCK", true, false) end
  if game_speed ~= 1.0 then pcall(vh.native, "MISC::SET_TIME_SCALE", game_speed) end
  local pid = nil
  if explosive_ammo or fire_ammo or explosive_melee or gravity_shots then
    local ok_p, p = pcall(vh.native, "PLAYER::PLAYER_ID")
    if ok_p and p then pid = p end
  end
  if pid then
    if explosive_ammo then pcall(vh.native, "MISC::SET_EXPLOSIVE_AMMO_THIS_FRAME", pid) end
    if fire_ammo then pcall(vh.native, "MISC::SET_FIRE_AMMO_THIS_FRAME", pid) end
    if explosive_melee then pcall(vh.native, "MISC::SET_EXPLOSIVE_MELEE_THIS_FRAME", pid) end
    if gravity_shots and vh.raycast then
      local ok_f, firing = pcall(vh.native, "PED::IS_PED_SHOOTING", vh.native("PLAYER::PLAYER_PED_ID"))
      if ok_f and firing then
        local ok_rc, hit = pcall(vh.raycast, 120.0)
        if ok_rc and hit and hit.entity then
          pcall(vh.native, "ENTITY::APPLY_FORCE_TO_ENTITY", hit.entity, 1, 0.0, 0.0, 28.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
        end
      end
    end
  end
  if car_jump and vh.key_pressed and vh.key_pressed("SPACE") then
    local now = vh.ticks() or 0
    if now - last_car_jump_tick > 650 then
      local me = vh.native("PLAYER::PLAYER_PED_ID")
      if me and in_vehicle(me) then
        local ok_v, car = pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
        if ok_v and car then
          last_car_jump_tick = now
          pcall(vh.native, "ENTITY::APPLY_FORCE_TO_ENTITY", car, 1, 0.0, 0.0, 12.5, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
        end
      end
    end
  end
  if super_jump and vh.key_pressed and vh.key_pressed("SPACE") then
    local now = vh.ticks() or 0
    if now - last_jump_tick > 650 then
      last_jump_tick = now
      local me = vh.native("PLAYER::PLAYER_PED_ID")
      if me and not in_vehicle(me) then
        local dst = vh.native("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", me, { x = 0.0, y = 1.6, z = 4.2 })
        if dst then
          pcall(vh.native, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", me, dst, false, false, false, 0.0)
        end
      end
    end
  end
end)

-- ===== CONFIGURACAO DO HUB VISUAL UNIFICADO GAMER BUNKER BR (HOME + 9 CATEGORIAS) =====
if hub then
  -- Gerador deterministico leve de atributos (sem custo de natives por frame!)
  local function veh_stats(name, base_v, base_a, base_f, base_t)
    local h = 0
    for i = 1, #name do h = (h * 31 + string.byte(name, i)) % 997 end
    local function cl(v) return math.max(2, math.min(8, v)) end
    return {
      { "Velocidade", cl(base_v + (h % 3) - 1) },
      { "Aceleracao", cl(base_a + ((h // 3) % 3) - 1) },
      { "Frenagem",   cl(base_f + ((h // 9) % 3) - 1) },
      { "Tracao",     cl(base_t + ((h // 27) % 3) - 1) },
    }
  end

  local function make_veh_items(modelos, tag, color, b_v, b_a, b_f, b_t)
    local list = {}
    for _, mname in ipairs(modelos) do
      local mn = mname
      list[#list + 1] = {
        label = mn,
        tag = tag,
        desc = "Spawn imediato em Leonida (" .. tag .. ")",
        color = color,
        fav_id = "veh:" .. mn,
        stats = veh_stats(mn, b_v, b_a, b_f, b_t),
        action_label = "Spawn Veiculo  >",
        on_select = function()
          local c = spawnar_veiculo(mn, nil, "BUNKERBR", false, nil)
          if c then vh.notify("Spawnado: " .. mn) end
        end,
      }
    end
    return list
  end

  local function nome_amigavel_animal(raw_name)
    local s = string.lower(tostring(raw_name or ""))
    -- Remove prefixos comuns de animais (crm_, crf_, cr_, a_c_)
    s = string.gsub(s, "^cr[a-z]?_", "")
    s = string.gsub(s, "^a_c_", "")
    -- Remove sufixos tecnicos (_m_00, _f_01, _01, _02...)
    s = string.gsub(s, "_[mf]_%d+$", "")
    s = string.gsub(s, "_%d+$", "")
    s = string.gsub(s, "_", " ")
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    if s == "" then s = tostring(raw_name or "Animal") end
    -- Capitaliza cada palavra
    s = string.gsub(" " .. s, "%s(%l)", function(c) return " " .. string.upper(c) end)
    return string.sub(s, 2)
  end

  local function make_ped_items(bucket, tag, color, keep_open, friendly_animal)
    local list = {}
    for _, p in ipairs(bucket or {}) do
      local raw_nm = tostring(p.name or "")
      local lbl = friendly_animal and nome_amigavel_animal(raw_nm) or (p.shown or p.name)
      local pkey = p.key
      list[#list + 1] = {
        label = lbl,
        tag = tag,
        desc = "Modelo: " .. raw_nm .. " (Fixo sem loop!)",
        color = color,
        fav_id = "ped:" .. tostring(pkey),
        stats = {
          { "Fidelidade", 8 },
          { "Sem Loop",   8 },
          { "Estavel",    7 },
          { "Leonida",    7 },
        },
        action_label = friendly_animal and "Virar Animal  >" or "Selecionar  >",
        close_before = not keep_open,
        on_select = function()
          virar_personagem_fixo(pkey, lbl)
        end,
      }
    end
    if friendly_animal then
      table.sort(list, function(a, b)
        return string.lower(a.label) < string.lower(b.label)
      end)
    end
    return list
  end

  local function matches_any(s, pats)
    for _, pat in ipairs(pats) do
      if string.find(s, pat, 1, true) then return true end
    end
    return false
  end

  local function find_cat_models(substr)
    for _, c in ipairs(CATEGORIAS) do
      if string.find(c.nome, substr, 1, true) then return c.modelos end
    end
    return {}
  end

  local function abrir_busca_visual()
    vh.ask_text("Digite parte do nome (ex: mandy, bear, cat, dog, whale, police)", "mandy", function(txt)
      if not txt or txt == "" then
        hub.open()
        return
      end
      local q = string.lower(txt)
      local hits = {}
      local k_exact = vh.find_model(txt)
      if k_exact then
        hits[#hits + 1] = {
          label = txt,
          tag = "EXATO",
          desc = "Modelo exato encontrado! (Fixo sem loop)",
          color = 0xFF1493FF,
          fav_id = "ped:" .. tostring(k_exact),
          stats = { { "Match", 8 }, { "Sem Loop", 8 }, { "Estavel", 7 }, { "Leonida", 8 } },
          action_label = "Selecionar  >",
          close_before = true,
          on_select = function() virar_personagem_fixo(k_exact, txt) end,
        }
      end
      for _, p in ipairs(all_peds or {}) do
        local nm = string.lower(tostring(p.name or ""))
        local sh = string.lower(tostring(p.shown or ""))
        if string.find(nm, q, 1, true) or string.find(sh, q, 1, true) then
          local lbl = p.shown or p.name
          local pk = p.key
          hits[#hits + 1] = {
            label = lbl,
            tag = "BUSCA",
            desc = "Modelo: " .. tostring(p.name or ""),
            color = 0xFF70A6FF,
            fav_id = "ped:" .. tostring(pk),
            stats = { { "Match", 7 }, { "Sem Loop", 8 }, { "Estavel", 7 }, { "Leonida", 7 } },
            action_label = "Selecionar  >",
            close_before = true,
            on_select = function() virar_personagem_fixo(pk, lbl) end,
          }
          if #hits >= 48 then break end
        end
      end
      if #hits == 0 then
        hits[1] = {
          label = "Nada encontrado",
          tag = "VAZIO",
          desc = "Nenhum personagem para: " .. tostring(txt),
          action_label = "Nova Busca  >",
          on_select = abrir_busca_visual,
        }
      end
      hub.open_category(6, { name = "Busca: " .. txt, items = hits })
    end)
  end

  local WEAPON_META = {
    [0x5875B5DC] = { tag = "PISTOLA",  sub = "pistol",   s = { { "Dano", 4 }, { "Precisao", 6 }, { "Alcance", 4 }, { "Cadencia", 5 } } },
    [0x29EB8AE0] = { tag = "PISTOLA",  sub = "pistol",   s = { { "Dano", 6 }, { "Precisao", 5 }, { "Alcance", 4 }, { "Cadencia", 3 } } },
    [0x3B209582] = { tag = "SMG",      sub = "pistol",   s = { { "Dano", 5 }, { "Precisao", 5 }, { "Alcance", 5 }, { "Cadencia", 8 } } },
    [0x73C0E6BD] = { tag = "ESCOPETA", sub = "rifle",    s = { { "Dano", 8 }, { "Precisao", 4 }, { "Alcance", 3 }, { "Cadencia", 3 } } },
    [0x298D4E30] = { tag = "RIFLE",    sub = "rifle",    s = { { "Dano", 6 }, { "Precisao", 7 }, { "Alcance", 7 }, { "Cadencia", 7 } } },
    [0x5DD5E66D] = { tag = "RIFLE AK", sub = "rifle",    s = { { "Dano", 7 }, { "Precisao", 6 }, { "Alcance", 7 }, { "Cadencia", 6 } } },
    [0xF6F083A9] = { tag = "SNIPER",   sub = "rifle",    s = { { "Dano", 8 }, { "Precisao", 8 }, { "Alcance", 8 }, { "Cadencia", 2 } } },
    [0x9A605B86] = { tag = "EXPLOSIVO",sub = "explos",   s = { { "Dano", 8 }, { "Precisao", 5 }, { "Alcance", 7 }, { "Cadencia", 1 } } },
    [0xC24E18BF] = { tag = "GRANADA",  sub = "explos",   s = { { "Dano", 8 }, { "Precisao", 4 }, { "Alcance", 4 }, { "Cadencia", 2 } } },
    [0x517AB3F0] = { tag = "MOLOTOV",  sub = "explos",   s = { { "Dano", 6 }, { "Precisao", 4 }, { "Alcance", 4 }, { "Cadencia", 2 } } },
    [0x25EAE03C] = { tag = "C4",       sub = "explos",   s = { { "Dano", 8 }, { "Precisao", 6 }, { "Alcance", 5 }, { "Cadencia", 2 } } },
  }

  local function classificar_arma(nm_raw, hash)
    local meta = WEAPON_META[hash]
    if meta then return meta.tag, meta.sub, meta.s end
    local s = string.lower(tostring(nm_raw or ""))
    if string.find(s, "revolv", 1, true) or string.find(s, "38", 1, true) or string.find(s, "magnum", 1, true) then
      return "REVOLVER", "pistol", { { "Dano", 7 }, { "Precisao", 6 }, { "Alcance", 5 }, { "Cadencia", 3 } }
    elseif string.find(s, "pistol", 1, true) or string.find(s, "glock", 1, true) or string.find(s, "ap", 1, true) or string.find(s, "handgun", 1, true) then
      return "PISTOLA", "pistol", { { "Dano", 5 }, { "Precisao", 6 }, { "Alcance", 4 }, { "Cadencia", 6 } }
    elseif string.find(s, "smg", 1, true) or string.find(s, "uzi", 1, true) or string.find(s, "mp", 1, true) then
      return "SMG", "pistol", { { "Dano", 5 }, { "Precisao", 5 }, { "Alcance", 5 }, { "Cadencia", 8 } }
    elseif string.find(s, "shotgun", 1, true) or string.find(s, "pump", 1, true) then
      return "ESCOPETA", "rifle", { { "Dano", 8 }, { "Precisao", 4 }, { "Alcance", 3 }, { "Cadencia", 3 } }
    elseif string.find(s, "sniper", 1, true) or string.find(s, "marksman", 1, true) then
      return "SNIPER", "rifle", { { "Dano", 8 }, { "Precisao", 8 }, { "Alcance", 8 }, { "Cadencia", 2 } }
    elseif string.find(s, "rifle", 1, true) or string.find(s, "carbine", 1, true) or string.find(s, "ak", 1, true) or string.find(s, "mg", 1, true) then
      return "RIFLE", "rifle", { { "Dano", 7 }, { "Precisao", 7 }, { "Alcance", 7 }, { "Cadencia", 7 } }
    elseif string.find(s, "grenade", 1, true) or string.find(s, "molotov", 1, true) or string.find(s, "rpg", 1, true) or string.find(s, "launcher", 1, true) or string.find(s, "bomb", 1, true) or string.find(s, "c4", 1, true) then
      return "EXPLOSIVO", "explos", { { "Dano", 8 }, { "Precisao", 5 }, { "Alcance", 6 }, { "Cadencia", 2 } }
    end
    return "ARMA", "all", { { "Dano", 6 }, { "Precisao", 6 }, { "Alcance", 6 }, { "Cadencia", 6 } }
  end

  local function build_weapon_items(filter_sub, include_kit)
    local out = {}
    local seen = {}
    if include_kit then
      out[#out + 1] = {
        label = "Kit Assassino (5)",
        tag = "KIT PRO",
        desc = "Pistola + SMG + Rifle + Sniper + Escopeta + Colete 100%!",
        color = 0xFF1493FF,
        stats = { { "Dano", 8 }, { "Precisao", 8 }, { "Alcance", 8 }, { "Cadencia", 7 } },
        action_label = "Equipar Kit  >",
        on_select = dar_kit_assassino,
      }
      out[#out + 1] = {
        label = "Pente Alongado (999)",
        tag = "PENTE MAX",
        desc = "Coloca 999 balas no pente da arma atual + pente infinito!",
        color = 0x00F5D4FF,
        stats = { { "Capacidade", 8 }, { "Cadencia", 8 }, { "Recarga", 8 }, { "Pratico", 8 } },
        action_label = "Aplicar Pente  >",
        on_select = ativar_pente_alongado_atual,
      }
    end
    for _, a in ipairs(ARMAS_GTA6) do
      seen[a.hash] = true
      local tag, sub, st = classificar_arma(a.nome, a.hash)
      if not filter_sub or sub == filter_sub then
        local ah, an = a.hash, a.nome
        out[#out + 1] = {
          label = an,
          tag = tag,
          desc = "Equipar " .. tostring(an) .. " c/ municao cheia (" .. tag .. ")",
          color = 0xFF5A5AFF,
          fav_id = "wpn:" .. tostring(ah),
          stats = st,
          action_label = "Equipar Arma  >",
          on_select = function() dar_arma_verificada(ah, an, filter_sub == "pistol") end,
        }
      end
    end
    local ok_w, wlist = pcall(vh.weapons)
    if ok_w and type(wlist) == "table" then
      for _, w in ipairs(wlist) do
        local ah = w.hash or w.key or w.id
        local an = w.label or w.name
        if ah and an and not seen[ah] then
          seen[ah] = true
          local tag, sub, st = classificar_arma(tostring(w.name or "") .. " " .. tostring(an), ah)
          if not filter_sub or sub == filter_sub then
            out[#out + 1] = {
              label = tostring(an),
              tag = tag,
              desc = "Arma nativa do jogo (" .. tag .. ")",
              color = 0xB967FFFF,
              fav_id = "wpn:" .. tostring(ah),
              stats = st,
              action_label = "Equipar Arma  >",
              on_select = function() dar_arma_verificada(ah, tostring(an), sub == "pistol") end,
            }
          end
        end
      end
    end
    return out
  end

  local carros_tabs = {
    {
      name = "Uno & Tools",
      items = {
        {
          label = "Spawn Fiat Uno",
          tag = "FIRMA BR",
          desc = "Fiat Uno real c/ escada no teto opcional!",
          color = 0xFF1493FF,
          stats = { { "Velocidade", 6 }, { "Aceleracao", 8 }, { "Frenagem", 6 }, { "Tracao", 7 } },
          action_label = "Spawnar Uno  >",
          on_select = spawnar_uno,
        },
        {
          label = function() return com_escada and "Escada: ON" or "Escada: OFF" end,
          tag = "ACESSORIO",
          desc = "Alterna a lendaria escada de firma no teto!",
          color = 0x00F5D4FF,
          stats = { { "Velocidade", 8 }, { "Respeito", 8 }, { "Peso", 2 }, { "Estilo", 8 } },
          action_label = "Alternar  >",
          on_select = function()
            com_escada = not com_escada
            vh.notify(com_escada and "Escada no teto ATIVADA!" or "Escada no teto desativada.")
          end,
        },
        {
          label = function() return "Base: " .. UNO_BASES[uno_modelo_idx].modelo end,
          tag = "MODELO",
          desc = function() return UNO_BASES[uno_modelo_idx].nome end,
          color = 0xB967FFFF,
          action_label = "Trocar Base  >",
          on_select = function()
            uno_modelo_idx = (uno_modelo_idx % #UNO_BASES) + 1
            vh.notify("Base do Uno: " .. UNO_BASES[uno_modelo_idx].nome)
          end,
        },
        {
          label = function() return "Cor: " .. CORES[cor_idx].nome end,
          tag = "PINTURA",
          desc = "Troca a cor do Uno (aplica na hora se spawnado!)",
          color = 0xFF4FD8FF,
          action_label = "Trocar Cor  >",
          on_select = function()
            cor_idx = (cor_idx % #CORES) + 1
            if last_car then pcall(vh.vehicle_paint_nearest, last_car, 1, CORES[cor_idx].rgb) end
            vh.notify("Cor do Uno: " .. CORES[cor_idx].nome)
          end,
        },
        {
          label = function() return "Placa: " .. PLACAS[placa_idx] end,
          tag = "PLACA",
          desc = "Personaliza a placa do seu Uno de firma!",
          action_label = "Trocar Placa  >",
          on_select = function()
            placa_idx = (placa_idx % #PLACAS) + 1
            vh.notify("Placa do Uno: " .. PLACAS[placa_idx])
          end,
        },
        {
          label = function() return "Motor: " .. TURBOS[turbo_idx].nome end,
          tag = "TURBO",
          desc = "Alterna potencia (Original / Firma / Foguete MAX)",
          color = 0xFF5A5AFF,
          stats = { { "Velocidade", turbo_idx == 3 and 8 or (turbo_idx == 2 and 6 or 4) }, { "Aceleracao", turbo_idx == 3 and 8 or 5 }, { "Frenagem", 6 }, { "Tracao", 6 } },
          action_label = "Trocar Turbo  >",
          on_select = function()
            turbo_idx = (turbo_idx % #TURBOS) + 1
            if last_car then aplicar_turbo(last_car, TURBOS[turbo_idx]) end
            vh.notify("Motor: " .. TURBOS[turbo_idx].nome)
          end,
        },
        {
          label = "Consertar Carro",
          tag = "TOOL",
          desc = "Conserta e limpa sujeira do veiculo atual!",
          color = 0x00F5D4FF,
          action_label = "Consertar  >",
          on_select = function()
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false) or last_car
            if not car then return vh.notify("Entre em um veiculo primeiro!") end
            pcall(vh.native, "VEHICLE::SET_VEHICLE_FIXED", car)
            pcall(vh.native, "VEHICLE::SET_VEHICLE_DIRT_LEVEL", car, 0.0)
            vh.notify("Veiculo zerado!")
          end,
        },
        {
          label = "Pintar Rosa Choque",
          tag = "BUNKER BR",
          desc = "Pinta seu veiculo no rosa choque Gamer Bunker BR!",
          color = 0xFF1493FF,
          action_label = "Pintar  >",
          on_select = function()
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false) or last_car
            if not car then return vh.notify("Entre em um veiculo primeiro!") end
            pcall(vh.vehicle_paint_nearest, car, 1, "#FF1493")
            vh.notify("Pintado de Rosa Choque!")
          end,
        },
        {
          label = "Turbo Foguete MAX",
          tag = "BOOST",
          desc = "Ativa potencia maxima no veiculo atual!",
          color = 0xFF5A5AFF,
          action_label = "Ativar Turbo  >",
          on_select = function()
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false) or last_car
            if not car then return vh.notify("Entre em um veiculo primeiro!") end
            aplicar_turbo(car, TURBOS[3])
            vh.notify("Turbo Foguete ativado!")
          end,
        },
        {
          label = "Remover Spawnado",
          tag = "LIMPAR",
          desc = "Deleta o ultimo veiculo spawnado pelo mod.",
          action_label = "Remover  >",
          on_select = function()
            limpar_spawn_anterior()
            vh.notify("Veiculo spawnado removido.")
          end,
        },
        {
          label = function() return veh_god and "Carro Deus: ON" or "Carro Deus: OFF" end,
          tag = "BLINDAGEM",
          desc = "Deixa seu veiculo atual invencivel!",
          color = 0xFF1493FF,
          action_label = "Alternar  >",
          on_select = function()
            veh_god = not veh_god
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false)
            if car then pcall(vh.native, "ENTITY::SET_ENTITY_INVINCIBLE", car, veh_god) end
            vh.notify(veh_god and "Carro Invencivel ATIVADO!" or "Carro Invencivel desativado.")
          end,
        },
        {
          label = function() return veh_autorepair and "Auto-Reparo: ON" or "Auto-Reparo: OFF" end,
          tag = "OFICINA",
          desc = "Mantem o veiculo sempre novo e limpo!",
          color = 0x00F5D4FF,
          action_label = "Alternar  >",
          on_select = function()
            veh_autorepair = not veh_autorepair
            vh.notify(veh_autorepair and "Auto-Reparo ATIVADO!" or "Auto-Reparo desativado.")
          end,
        },
        {
          label = function() return veh_bulletproof_tyres and "Pneus Blind: ON" or "Pneus Blind: OFF" end,
          tag = "BLINDAGEM",
          desc = "Impede os pneus do seu veiculo de furar!",
          color = 0xB967FFFF,
          action_label = "Alternar  >",
          on_select = function()
            veh_bulletproof_tyres = not veh_bulletproof_tyres
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false)
            if car then pcall(vh.native, "VEHICLE::SET_VEHICLE_TYRES_CAN_BURST", car, not veh_bulletproof_tyres) end
            vh.notify(veh_bulletproof_tyres and "Pneus Blindados ATIVADOS!" or "Pneus Blindados desativados.")
          end,
        },
        {
          label = function() return veh_invisible and "Carro Invis: ON" or "Carro Invis: OFF" end,
          tag = "FURTIVO",
          desc = "Deixa seu veiculo atual invisivel!",
          color = 0x7CF6FFFF,
          action_label = "Alternar  >",
          on_select = function()
            veh_invisible = not veh_invisible
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local car = me and vh.native("PED::GET_VEHICLE_PED_IS_USING", me, false)
            if car then pcall(vh.native, "ENTITY::SET_ENTITY_VISIBLE", car, not veh_invisible) end
            vh.notify(veh_invisible and "Carro Invisivel ATIVADO!" or "Carro visivel novamente.")
          end,
        },
      },
    },
    {
      name = "Trabalho Uber",
      items = {
        {
          label = "UberX (Curta)",
          tag = "$350",
          desc = "Pegue um passageiro perto e leve pelo GPS!",
          color = 0x00F5D4FF,
          stats = { { "Distancia", 3 }, { "Pagamento", 4 }, { "Facilidade", 8 }, { "Diversao", 7 } },
          action_label = "Iniciar Corrida  >",
          close_before = true,
          on_select = function() iniciar_uber(1) end,
        },
        {
          label = "Uber Comfort (Media)",
          tag = "$850",
          desc = "Corrida media pela cidade com bom pagamento!",
          color = 0xFF1493FF,
          stats = { { "Distancia", 5 }, { "Pagamento", 6 }, { "Facilidade", 6 }, { "Diversao", 8 } },
          action_label = "Iniciar Corrida  >",
          close_before = true,
          on_select = function() iniciar_uber(2) end,
        },
        {
          label = "Uber VIP (Longa)",
          tag = "$1.800",
          desc = "Viagem longa de luxo com recompensa alta!",
          color = 0xFFC43DFF,
          stats = { { "Distancia", 8 }, { "Pagamento", 8 }, { "Facilidade", 5 }, { "Diversao", 8 } },
          action_label = "Iniciar Corrida  >",
          close_before = true,
          on_select = function() iniciar_uber(3) end,
        },
        {
          label = "Meus Ganhos Uber",
          tag = "5.0 *",
          desc = "Mostra total de corridas e dinheiro ganho.",
          color = 0x2ECC71FF,
          action_label = "Ver Ganhos  >",
          on_select = function()
            local r, e = ler_stats_uber()
            vh.notify("Motorista Uber | Corridas: " .. tostring(r) .. " | Ganhos: " .. formatar_dolar(e) .. " | Nota: 5.0*")
          end,
        },
        {
          label = "Cancelar Corrida",
          tag = "PARAR",
          desc = "Cancela a corrida de Uber ativa.",
          color = 0xFF5A5AFF,
          action_label = "Cancelar  >",
          on_select = function() limpar_uber(true) end,
        },
        {
          label = "Cacador de Fuga",
          tag = "$1.200",
          desc = "Perseguicao policial: intercepte o fugitivo!",
          color = 0xFF5A5AFF,
          action_label = "Iniciar  >",
          close_before = true,
          on_select = iniciar_cacador_fuga,
        },
        {
          label = "Entrega Moto",
          tag = "$650",
          desc = "Entrega expressa de moto ate o GPS!",
          color = 0xFF7300FF,
          action_label = "Iniciar  >",
          close_before = true,
          on_select = iniciar_entrega_moto,
        },
      },
    },
    {
      name = "Carro Turbo",
      items = {
        {
          label = function() return car_jump and "Pulo Carro: ON" or "Pulo Carro: OFF" end,
          tag = "ESPACO",
          color = 0xFF1493FF,
          desc = "Aperte ESPACO dirigindo para pular com o carro!",
          action_label = "Alternar  >",
          on_select = function()
            car_jump = not car_jump
            vh.notify(car_jump and "Pulo de Carro ATIVADO (Espaco)!" or "Pulo de Carro desativado.")
          end,
        },
        {
          label = "Super Freio",
          tag = "FREIO",
          color = 0xFF7300FF,
          desc = "Para o veiculo instantaneamente!",
          action_label = "Frear Agora  >",
          on_select = function()
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local ok_v, car = me and pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
            if ok_v and car then
              pcall(vh.native, "VEHICLE::SET_VEHICLE_FORWARD_SPEED", car, 0.0)
              vh.notify("Super Freio aplicado!")
            else
              vh.notify("Entre em um veiculo primeiro!")
            end
          end,
        },
        { label = "Motor Turbo 2x", tag = "2X", color = 0x00F5D4FF, desc = "Dobra a potencia e velocidade maxima!", action_label = "Ativar 2x  >", on_select = function() aplicar_motor_turbo(2) end },
        { label = "Motor Turbo 4x", tag = "4X", color = 0xFF1493FF, desc = "Quadruplica a potencia do motor!", action_label = "Ativar 4x  >", on_select = function() aplicar_motor_turbo(4) end },
        { label = "Motor Normal 1x",tag = "1X", color = 0x2ECC71FF, desc = "Volta o motor ao padrao.", action_label = "Normal 1x  >", on_select = function() aplicar_motor_turbo(1) end },
        {
          label = function() return car_drift and "Drift Mode: ON" or "Drift Mode: OFF" end,
          tag = "DRIFT",
          color = 0xFFC43DFF,
          desc = "Reduz aderencia para fazer drift facil!",
          action_label = "Alternar  >",
          on_select = function()
            car_drift = not car_drift
            local me = vh.native("PLAYER::PLAYER_PED_ID")
            local ok_v, car = me and pcall(vh.native, "PED::GET_VEHICLE_PED_IS_USING", me, false)
            if ok_v and car then pcall(vh.native, "VEHICLE::SET_VEHICLE_REDUCE_GRIP", car, car_drift) end
            vh.notify(car_drift and "Drift Mode ATIVADO!" or "Drift Mode desativado.")
          end,
        },
        {
          label = function() return "Neon: " .. NEON_CORES[(car_neon_idx % #NEON_CORES) + 1].nome end,
          tag = "NEON",
          color = 0xFF7300FF,
          desc = "Liga neon Rosa Choque, Laranja ou Ciano embaixo do carro!",
          action_label = "Trocar Neon  >",
          on_select = alternar_neon_carro,
        },
      },
    },
    { name = "Compactos",  items = make_veh_items(find_cat_models("Compactos"),  "HATCH",   0xB967FFFF, 5, 6, 6, 6) },
    { name = "Esportivos", items = make_veh_items(find_cat_models("Esportivos"), "SUPER",   0xFF1493FF, 8, 8, 7, 7) },
    { name = "Sedas",      items = make_veh_items(find_cat_models("Sedas"),      "SEDA",    0x7CF6FFFF, 6, 5, 6, 6) },
    { name = "Muscle",     items = make_veh_items(find_cat_models("Muscle"),     "MUSCLE",  0xFFC43DFF, 7, 7, 5, 5) },
    { name = "SUVs",       items = make_veh_items(find_cat_models("SUVs"),       "OFFROAD", 0x00F5D4FF, 6, 5, 6, 8) },
    { name = "Onibus",     items = make_veh_items(find_cat_models("Onibus"),     "ONIBUS",  0xFF9F1CFF, 4, 3, 4, 6) },
    { name = "Vans",       items = make_veh_items(find_cat_models("Vans"),       "VAN",     0xA29BFEFF, 4, 4, 5, 6) },
    { name = "Caminhoes",  items = make_veh_items(find_cat_models("Caminhoes"),  "PESADO",  0xE17055FF, 3, 2, 4, 7) },
    { name = "Policia",    items = make_veh_items(find_cat_models("Policia"),    "TATICO",  0xFF5A5AFF, 7, 6, 7, 7) },
    { name = "Barcos",     items = make_veh_items(find_cat_models("Barcos"),     "NAUTICO", 0x00CEFFFF, 6, 6, 5, 5) },
    { name = "Favoritos",  is_fav_tab = true },
  }

  local animais_todos = make_ped_items(PED_CATS[2].itens, "ANIMAL", 0xFFC43DFF, true, true)
  local PAT_SELVAGENS = { "alligator", "gator", "bear", "cougar", "panther", "lion", "boar", "deer", "coyote", "fox", "wolf", "raccoon", "snake", "armadillo", "rabbit", "squirrel", "skunk", "opossum", "iguana", "frog", "toad", "lizard", "rat", "bobcat", "hog", "pig", "cow", "bull", "bat" }
  local PAT_PETS = { "dog", "cat", "hound", "retriever", "shepherd", "rottweiler", "husky", "poodle", "pug", "terrier", "chihuahua", "puppy", "kitten", "pitbull", "beagle", "collie", "bulldog", "labrador", "corgi", "doberman", "boxer" }
  local PAT_AVES_MAR = { "bird", "eagle", "hawk", "owl", "parrot", "seagull", "pelican", "heron", "duck", "crow", "pigeon", "flamingo", "chicken", "rooster", "shark", "dolphin", "whale", "turtle", "ray", "fish", "crab", "manatee", "orca", "seal", "osprey", "vulture", "macaw", "ibis", "egret", "stork", "swan", "goose", "cormorant", "cardinal", "sparrow", "gull", "spoonbill", "lobster", "shrimp", "octopus", "jelly", "stingray", "barracuda", "tarpon", "snook", "marlin", "tuna" }
  local PAT_EXCLUDE_PETS = { "bobcat", "catfish", "cattle" }
  local animais_selvagens, animais_pets, animais_aves_mar = {}, {}, {}
  for _, it in ipairs(animais_todos) do
    local dlow = string.lower(tostring(it.desc or "") .. " " .. tostring(it.label or ""))
    if matches_any(dlow, PAT_PETS) and not matches_any(dlow, PAT_EXCLUDE_PETS) then
      animais_pets[#animais_pets + 1] = it
    elseif matches_any(dlow, PAT_AVES_MAR) then
      animais_aves_mar[#animais_aves_mar + 1] = it
    elseif matches_any(dlow, PAT_SELVAGENS) or matches_any(dlow, PAT_EXCLUDE_PETS) then
      animais_selvagens[#animais_selvagens + 1] = it
    end
  end

  local ped_destaques = {
    {
      label = "Voltar ao Original",
      tag = "SALVAR",
      desc = "Volta ao personagem original e reativa autosave!",
      color = 0x00F5D4FF,
      stats = { { "Autosave", 8 }, { "Estavel", 8 }, { "Historia", 8 }, { "Seguro", 8 } },
      action_label = "Voltar Agora  >",
      on_select = voltar_personagem_original,
    },
    {
      label = "Mandy (Fixa)",
      tag = "DESTAQUE",
      desc = "Sem loop de 60s! Autosave pausado automaticamente.",
      color = 0xFF1493FF,
      preview = "ui_prev_mandy.png",
      fav_id = "ped_name:cs_mandy",
      stats = { { "Fidelidade", 8 }, { "Sem Loop", 8 }, { "Estavel", 8 }, { "Leonida", 8 } },
      action_label = "Virar Mandy  >",
      on_select = function() virar_personagem_fixo(vh.find_model("cs_mandy"), "Mandy") end,
    },
    {
      label = "Linda (Fixa)",
      tag = "DESTAQUE",
      desc = "Sem loop de 60s! Autosave pausado automaticamente.",
      color = 0xFF4FD8FF,
      preview = "ui_prev_linda.png",
      fav_id = "ped_name:cs_linda",
      stats = { { "Fidelidade", 8 }, { "Sem Loop", 8 }, { "Estavel", 8 }, { "Leonida", 8 } },
      action_label = "Virar Linda  >",
      on_select = function() virar_personagem_fixo(vh.find_model("cs_linda"), "Linda") end,
    },
    {
      label = "Luis (Fixo)",
      tag = "DESTAQUE",
      desc = "Sem loop de 60s! Autosave pausado automaticamente.",
      color = 0x7CF6FFFF,
      preview = "ui_prev_luis.png",
      fav_id = "ped_name:cs_luis",
      stats = { { "Fidelidade", 8 }, { "Sem Loop", 8 }, { "Estavel", 8 }, { "Leonida", 8 } },
      action_label = "Virar Luis  >",
      on_select = function() virar_personagem_fixo(vh.find_model("cs_luis"), "Luis") end,
    },
    {
      label = "Maleek Rivers",
      tag = "DESTAQUE",
      desc = "Sem loop de 60s! Autosave pausado automaticamente.",
      color = 0xB967FFFF,
      preview = "ui_prev_maleek.png",
      fav_id = "ped_name:cs_maleek_rivers",
      stats = { { "Fidelidade", 8 }, { "Sem Loop", 8 }, { "Estavel", 8 }, { "Leonida", 8 } },
      action_label = "Virar Maleek  >",
      on_select = function() virar_personagem_fixo(vh.find_model("cs_maleek_rivers"), "Maleek Rivers") end,
    },
    {
      label = "Buscar por Nome",
      tag = "BUSCA",
      desc = "Filtra qualquer um dos 2.714 modelos na grade!",
      color = 0xFF70A6FF,
      action_label = "Abrir Busca  >",
      close_before = true,
      on_select = abrir_busca_visual,
    },
    {
      label = "Copiar Roupa NPC",
      tag = "ROUPAS",
      desc = "Copia as pecas vestidas do NPC mais proximo.",
      color = 0xFFC43DFF,
      action_label = "Copiar Roupa  >",
      on_select = copiar_roupa_npc_proximo,
    },
    {
      label = "Salvar Roupas",
      tag = "ROUPAS",
      desc = "Salva suas pecas atuais em memoria.",
      action_label = "Salvar Pecas  >",
      on_select = salvar_pecas_atuais,
    },
    {
      label = "Reaplicar Roupas",
      tag = "ROUPAS",
      desc = "Reaplica as pecas de roupa salvas.",
      action_label = "Reaplicar  >",
      on_select = aplicar_pecas_salvas,
    },
  }

  hub.setup({
    -- 1. Assassino de Aluguel
    {
      label = "Assassino de Aluguel",
      card = "ui_card_1_assassino.png",
      preview = "ui_prev_1_assassino.png",
      desc = "Contratos c/ Voz Neural BR embutida!",
      status = function()
        local done, earned = ler_stats_assassino()
        return patente_por_contratos(done) .. " | " .. tostring(done) .. " feitos | " .. formatar_dolar(earned)
      end,
      action_label = "Iniciar Contrato  >",
      tabs = {
        {
          name = "Contratos",
          items = {
            {
              label = "Contrato Rapido",
              tag = "$1.500",
              desc = "Alvo a pe em Leonida. Ideal para aquecer!",
              color = 0x2ECC71FF,
              stats = { { "Recompensa", 3 }, { "Perigo", 3 }, { "Escolta", 1 }, { "Dificuldade", 2 } },
              action_label = "Iniciar ($1.500) >",
              close_before = true,
              on_select = function() iniciar_contrato(1) end,
            },
            {
              label = "Profissional",
              tag = "$4.000",
              desc = "Alvo armado + 2 guarda-costas!",
              color = 0xF1C40FFF,
              stats = { { "Recompensa", 5 }, { "Perigo", 5 }, { "Escolta", 5 }, { "Dificuldade", 5 } },
              action_label = "Iniciar ($4.000) >",
              close_before = true,
              on_select = function() iniciar_contrato(2) end,
            },
            {
              label = "Alvo em Fuga",
              tag = "$7.500",
              desc = "Perseguicao de carro pelas ruas de Leonida!",
              color = 0xE74C3CFF,
              stats = { { "Recompensa", 7 }, { "Perigo", 6 }, { "Escolta", 2 }, { "Dificuldade", 7 } },
              action_label = "Iniciar ($7.500) >",
              close_before = true,
              on_select = function() iniciar_contrato(3) end,
            },
            {
              label = "Chefao Leonida",
              tag = "$15.000",
              desc = "Chefao blindado + 3 escoltas armados!",
              color = 0xFF1493FF,
              stats = { { "Recompensa", 8 }, { "Perigo", 8 }, { "Escolta", 8 }, { "Dificuldade", 8 } },
              action_label = "Iniciar ($15.000)>",
              close_before = true,
              on_select = function() iniciar_contrato(4) end,
            },
            {
              label = "Cancelar Contrato",
              tag = "CANCELAR",
              desc = "Cancela o contrato ativo e limpa o mapa.",
              color = 0x95A5A6FF,
              action_label = "Cancelar Agora  >",
              on_select = cancelar_contrato,
            },
          },
        },
        {
          name = "Kit & Voz",
          items = {
            {
              label = "Kit Assassino (5)",
              tag = "ARMAS+COL",
              desc = "5 armas verificadas + colete 100% + vida cheia!",
              color = 0xFF1493FF,
              stats = { { "Dano", 8 }, { "Precisao", 8 }, { "Alcance", 8 }, { "Colete", 8 } },
              action_label = "Equipar Kit  >",
              on_select = dar_kit_assassino,
            },
            {
              label = function() return hitman_voz_ativa and "Voz BR: ON" or "Voz BR: OFF" end,
              tag = "VOZ NEURAL",
              desc = "Ativa ou silencia as falas do contratante BR.",
              color = 0x00F5D4FF,
              action_label = "Alternar Voz  >",
              on_select = function()
                hitman_voz_ativa = not hitman_voz_ativa
                pcall(function()
                  if vh.store and vh.store.set then vh.store.set("hitman_voice", hitman_voz_ativa) end
                end)
                if not hitman_voz_ativa then parar_voz_contratante() end
                vh.notify(hitman_voz_ativa and "Vozes Neurais BR ativadas!" or "Vozes Neurais BR silenciadas.")
              end,
            },
            {
              label = "Testar Voz BR",
              tag = "AUDIO",
              desc = "Toca uma fala neural do contratante agora!",
              color = 0xB967FFFF,
              action_label = "Tocar Teste  >",
              on_select = function() falar_contratante("contrato_rapido.wav", "Teste de radio do contratante Gamer Bunker BR!") end,
            },
            {
              label = "Ver Meu Ranking",
              tag = "CARREIRA",
              desc = "Mostra patente, contratos feitos e lucro total.",
              color = 0xFFC43DFF,
              action_label = "Ver Ranking  >",
              on_select = mostrar_ranking_assassino,
            },
          },
        },
      },
    },
    -- 2. Carros & Fiat Uno
    {
      label = "Carros & Fiat Uno",
      card = "ui_card_2_carros.png",
      preview = "ui_prev_2_carros.png",
      desc = "Fiat Uno real c/ escada + Garagem 325!",
      action_label = "Spawn Veiculo  >",
      tabs = carros_tabs,
    },
    -- 3. Motos
    {
      label = "Motos",
      card = "ui_card_3_motos.png",
      preview = "ui_prev_3_motos.png",
      desc = "Motos esportivas, quadriciclos e bikes!",
      action_label = "Spawn Moto  >",
      tabs = {
        { name = "Todas (32)", items = make_veh_items(find_cat_models("Motos"), "MOTO", 0xFF4FD8FF, 7, 8, 6, 6) },
        { name = "Favoritos",  is_fav_tab = true },
      },
    },
    -- 4. Helicopteros
    {
      label = "Helicopteros",
      card = "ui_card_4_helis.png",
      preview = "ui_prev_4_helis.png",
      desc = "Helicopteros e avioes de Leonida!",
      action_label = "Spawn Aeronave  >",
      tabs = {
        { name = "Todos (19)", items = make_veh_items(find_cat_models("Avioes"), "AEREO", 0x00F5D4FF, 8, 7, 6, 7) },
        { name = "Favoritos",  is_fav_tab = true },
      },
    },
    -- 5. Animais (261)
    {
      label = "Animais (261)",
      card = "ui_card_5_animais.png",
      preview = "ui_prev_5_animais.png",
      desc = "261 animais de Leonida sem loop de 60s!",
      action_label = "Virar Animal  >",
      tabs = {
        { name = "Todos",       items = animais_todos },
        { name = "Selvagens",   items = animais_selvagens },
        { name = "Caes/Gatos",  items = animais_pets },
        { name = "Aves & Mar",  items = animais_aves_mar },
        {
          name = "Habilidades",
          items = {
            {
              label = "Voltar ao Original",
              tag = "SALVAR",
              desc = "Retorna ao personagem original e reativa autosave.",
              color = 0x00F5D4FF,
              action_label = "Voltar Agora  >",
              on_select = voltar_personagem_original,
            },
            {
              label = "Pular (Animal)",
              tag = "ACAO",
              desc = "Salto para frente quando transformado em animal!",
              color = 0xFFC43DFF,
              action_label = "Pular  >",
              close_before = true,
              on_select = animal_pular,
            },
            {
              label = "Voar (Aves)",
              tag = "ACAO",
              desc = "Voa para frente (apenas passaros/aves).",
              color = 0x00F5D4FF,
              action_label = "Voar  >",
              close_before = true,
              on_select = animal_voar,
            },
            {
              label = "Buscar Animal",
              tag = "BUSCA",
              desc = "Filtra qualquer animal por nome na grade!",
              color = 0xFF70A6FF,
              action_label = "Abrir Busca  >",
              close_before = true,
              on_select = abrir_busca_visual,
            },
          },
        },
        { name = "Favoritos", is_fav_tab = true },
      },
    },
    -- 6. Personagens
    {
      label = "Personagens",
      card = "ui_card_6_personagens.png",
      preview = "ui_prev_6_personagens.png",
      desc = "2.714 personagens fixos sem loop!",
      action_label = "Selecionar  >",
      tabs = {
        { name = "Destaques", items = ped_destaques },
        { name = "Historia",  items = make_ped_items(PED_CATS[1].itens, "HISTORIA", 0xFF1493FF, true) },
        { name = "Gangues",   items = make_ped_items(PED_CATS[3].itens, "GANGUE",   0xE74C3CFF, true) },
        { name = "Policia",   items = make_ped_items(PED_CATS[4].itens, "POLICIA",  0x3498DBFF, true) },
        { name = "Praia",     items = make_ped_items(PED_CATS[5].itens, "PRAIA",    0x00F5D4FF, true) },
        { name = "Femininos", items = make_ped_items(PED_CATS[6].itens, "FEMININO", 0xFF70A6FF, true) },
        { name = "Masculinos",items = make_ped_items(PED_CATS[7].itens, "MASCULINO",0xB967FFFF, true) },
        { name = "Favoritos", is_fav_tab = true },
      },
    },
    -- 7. Policia & Jogador (Remover Policia + Modo Deus + Vida + Teleporte + Cheats!)
    {
      label = "Policia & Jogador",
      card = "ui_card_7_policia.png",
      preview = "ui_prev_7_busca.png",
      desc = "Remover policia, Deus, vida, pulo e teleporte!",
      action_label = "Executar / Ativar  >",
      tabs = {
        {
          name = "Policia",
          items = {
            { label = "REMOVER POLICIA", tag = "ZERAR TUDO", color = 0x00F5D4FF, desc = "Zera estrelas + Heat + rosto/roupa/carro!", stats = { { "Furtivo", 8 }, { "Estrelas", 0 }, { "Heat", 0 }, { "Seguranca", 8 } }, action_label = "Remover Agora  >", on_select = function() limpar_procurado_total(false) end },
            {
              label = function() return nunca_procurado and "Nunca Proc: ON" or "Nunca Proc: OFF" end,
              tag = "IMUNIDADE",
              color = 0xFF1493FF,
              desc = "Impede a policia de te perseguir!",
              action_label = "Alternar  >",
              on_select = function()
                nunca_procurado = not nunca_procurado
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if nunca_procurado then
                  pcall(vh.native, "PLAYER::SET_MAX_WANTED_LEVEL", 0)
                  if me then pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, true) end
                  limpar_procurado_total(true)
                  vh.notify("Nunca Procurado ATIVADO!")
                else
                  pcall(vh.native, "PLAYER::SET_MAX_WANTED_LEVEL", 5)
                  if me then
                    pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, false)
                    pcall(vh.native, "PLAYER::_SET_DISABLE_PLAYER_WANTED_LEVEL", me, false)
                  end
                  vh.notify("Nunca Procurado desativado.")
                end
              end,
            },
            {
              label = function() return police_ignore and "Policia Ign: ON" or "Policia Ign: OFF" end,
              tag = "FURTIVO",
              color = 0xB967FFFF,
              desc = "A policia ignora voce totalmente!",
              action_label = "Alternar  >",
              on_select = function()
                police_ignore = not police_ignore
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then pcall(vh.native, "PLAYER::SET_POLICE_IGNORE_PLAYER", me, police_ignore or nunca_procurado) end
                vh.notify(police_ignore and "Policia ignora voce ATIVADO!" or "Policia ignora desativado.")
              end,
            },
            {
              label = function() return everyone_ignore and "Todos Ign: ON" or "Todos Ign: OFF" end,
              tag = "FURTIVO",
              color = 0x7CF6FFFF,
              desc = "Todos os NPCs ignoram voce!",
              action_label = "Alternar  >",
              on_select = function()
                everyone_ignore = not everyone_ignore
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then pcall(vh.native, "PLAYER::SET_EVERYONE_IGNORE_PLAYER", me, everyone_ignore) end
                vh.notify(everyone_ignore and "Todos ignoram voce ATIVADO!" or "Todos ignoram desativado.")
              end,
            },
            { label = "1 Estrela", tag = "BUSCA", color = 0xF1C40FFF, desc = "Define procurado para 1 estrela.", action_label = "Aplicar 1*  >", on_select = function() definir_procurado(1) end },
            { label = "2 Estrelas",tag = "BUSCA", color = 0xF39C12FF, desc = "Define procurado para 2 estrelas.", action_label = "Aplicar 2*  >", on_select = function() definir_procurado(2) end },
            { label = "3 Estrelas",tag = "BUSCA", color = 0xE67E22FF, desc = "Define procurado para 3 estrelas.", action_label = "Aplicar 3*  >", on_select = function() definir_procurado(3) end },
            { label = "4 Estrelas",tag = "BUSCA", color = 0xE74C3CFF, desc = "Define procurado para 4 estrelas.", action_label = "Aplicar 4*  >", on_select = function() definir_procurado(4) end },
            { label = "5 Estrelas",tag = "MAXIMO",color = 0xFF1493FF, desc = "Nivel maximo de perseguicao!",     action_label = "Aplicar 5*  >", on_select = function() definir_procurado(5) end },
            { label = "Ver Status",tag = "STATUS",color = 0x7CF6FFFF, desc = "Mostra estrelas e Heat atual.",     action_label = "Consultar  >",  on_select = function()
              local me = vh.native("PLAYER::PLAYER_PED_ID")
              if not me then return end
              local ok_w, stars = pcall(vh.native, "PLAYER::GET_PLAYER_WANTED_LEVEL", me)
              local ok_h, heat = pcall(vh.game_field, me, "police.heat_tier")
              vh.notify("Estrelas: " .. tostring(ok_w and stars or 0) .. " | Heat: " .. tostring(ok_h and heat or 0))
            end },
          },
        },
        {
          name = "Jogador",
          items = {
            {
              label = function() return god_mode and "Modo Deus: ON" or "Modo Deus: OFF" end,
              tag = "IMORTAL",
              color = 0xFF1493FF,
              desc = "Invencibilidade total do personagem!",
              stats = { { "Vida", 8 }, { "Defesa", 8 }, { "Resistencia", 8 }, { "Imortal", 8 } },
              action_label = "Alternar Deus  >",
              on_select = function()
                god_mode = not god_mode
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then pcall(vh.native, "ENTITY::SET_ENTITY_INVINCIBLE", me, god_mode) end
                vh.notify(god_mode and "Modo Deus ATIVADO!" or "Modo Deus desativado.")
              end,
            },
            { label = "Vida + Colete", tag = "CURAR", color = 0x00F5D4FF, desc = "Restaura vida, colete 100% e stamina!", action_label = "Curar Agora  >", on_select = curar_tudo },
            {
              label = function() return stamina_inf and "Stamina Inf: ON" or "Stamina Inf: OFF" end,
              tag = "ENERGIA",
              color = 0x2ECC71FF,
              desc = "Corra e nade sem cansar nunca!",
              action_label = "Alternar  >",
              on_select = function()
                stamina_inf = not stamina_inf
                vh.notify(stamina_inf and "Stamina Infinita ATIVADA!" or "Stamina normal.")
              end,
            },
            {
              label = function() return no_ragdoll and "Sem Ragdoll: ON" or "Sem Ragdoll: OFF" end,
              tag = "EQUILIBRIO",
              color = 0xF1C40FFF,
              desc = "Nao cai nem capota ao bater!",
              action_label = "Alternar  >",
              on_select = function()
                no_ragdoll = not no_ragdoll
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then pcall(vh.native, "PED::SET_PED_CAN_RAGDOLL", me, not no_ragdoll) end
                vh.notify(no_ragdoll and "Sem Ragdoll ATIVADO!" or "Ragdoll normal.")
              end,
            },
            {
              label = function() return fast_run and "Correr Rap: ON" or "Correr Rap: OFF" end,
              tag = "VELOCIDADE",
              color = 0xFF4FD8FF,
              desc = "Aumenta velocidade de corrida (1.45x)!",
              action_label = "Alternar  >",
              on_select = function()
                fast_run = not fast_run
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then pcall(vh.native, "PED::SET_PED_MOVE_RATE_OVERRIDE", me, fast_run and 1.45 or 1.0) end
                vh.notify(fast_run and "Corrida Rapida ATIVADA!" or "Corrida normal.")
              end,
            },
            {
              label = function() return super_jump and "Super Pulo: ON" or "Super Pulo: OFF" end,
              tag = "SALTO",
              color = 0xB967FFFF,
              desc = "Aperte ESPACO a pe para dar um super salto!",
              action_label = "Alternar  >",
              on_select = function()
                super_jump = not super_jump
                vh.notify(super_jump and "Super Pulo ATIVADO! (Aperte ESPACO a pe)" or "Super Pulo desativado.")
              end,
            },
            {
              label = function() return ped_invisible and "Invisivel: ON" or "Invisivel: OFF" end,
              tag = "FURTIVO",
              color = 0x7CF6FFFF,
              desc = "Deixa seu personagem invisivel!",
              action_label = "Alternar  >",
              on_select = function()
                ped_invisible = not ped_invisible
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then pcall(vh.native, "ENTITY::SET_ENTITY_VISIBLE", me, not ped_invisible) end
                vh.notify(ped_invisible and "Invisivel ATIVADO!" or "Visivel novamente.")
              end,
            },
            {
              label = "Limpar Sujeira",
              tag = "VISUAL",
              color = 0xA29BFEFF,
              desc = "Tira lama e sangue do personagem.",
              action_label = "Limpar  >",
              on_select = function()
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then pcall(vh.native, "PED::CLEAR_PED_ENV_DIRT", me) end
                vh.notify("Personagem limpo!")
              end,
            },
          },
        },
        {
          name = "Teleporte",
          items = {
            { label = "Ir p/ Marcador", tag = "WAYPOINT", color = 0xFF1493FF, desc = "Teleporta para o pino marcado no mapa!", action_label = "Teleportar  >", close_before = true, on_select = teleportar_waypoint },
            { label = "Praia (Ocean)", tag = "PRAIA",    color = 0xFF7300FF, desc = "Vai direto para a praia de Vice City!", action_label = "Ir  >", close_before = true, on_select = function() teleportar_coord(320.0, -980.0, 29.0, "Praia") end },
            { label = "Aeroporto VCI", tag = "AVIAO",    color = 0x00F5D4FF, desc = "Vai para a pista do aeroporto!", action_label = "Ir  >", close_before = true, on_select = function() teleportar_coord(-1250.0, -2400.0, 14.0, "Aeroporto") end },
            { label = "Centro Cidade", tag = "CENTRO",   color = 0xB967FFFF, desc = "Vai para o centro urbano!", action_label = "Ir  >", close_before = true, on_select = function() teleportar_coord(-180.0, -600.0, 34.0, "Centro") end },
            { label = "Porto Viceport",tag = "PORTO",    color = 0xFFC43DFF, desc = "Vai para a area portuaria!", action_label = "Ir  >", close_before = true, on_select = function() teleportar_coord(850.0, -2850.0, 6.0, "Porto") end },
            { label = "Casa do Jason", tag = "CASA",     color = 0xFF1493FF, desc = "Volta para a regiao das Keys / Casa!", action_label = "Ir  >", close_before = true, on_select = function() teleportar_coord(-280.0, -3400.0, 5.0, "Casa do Jason") end },
            { label = "Norte / Serra", tag = "SERRA",    color = 0x2ECC71FF, desc = "Vai para as estradas ao norte!", action_label = "Ir  >", close_before = true, on_select = function() teleportar_coord(120.0, 1400.0, 35.0, "Norte / Serra") end },
            { label = "Subir +30m",    tag = "CIMA",     color = 0x00F5D4FF, desc = "Move 30 metros para cima.", action_label = "Subir  >", close_before = true, on_select = function() teleportar_offset(0.0, 0.0, 30.0, "Subiu +30m!") end },
            { label = "Avancar +30m",  tag = "FRENTE",   color = 0xB967FFFF, desc = "Move 30 metros para frente.", action_label = "Avancar  >", close_before = true, on_select = function() teleportar_offset(0.0, 30.0, 1.5, "Avancou +30m!") end },
            { label = "Buscar Ped",    tag = "BUSCA",    color = 0xFF70A6FF, desc = "Busca qualquer personagem ou animal!", action_label = "Abrir Busca  >", close_before = true, on_select = abrir_busca_visual },
          },
        },
      },
    },
    -- 8. Radio Spotify
    {
      label = "Radio Spotify",
      card = "ui_card_8_spotify.png",
      preview = "ui_prev_8_spotify.png",
      desc = "Controle Spotify App, Web e YT Music!",
      status = function()
        local st, lbl = ler_musica_spotify()
        if lbl and st and st ~= "OFF" then return st .. ": " .. lbl end
        return "Abra Spotify no PC p/ ouvir!"
      end,
      action_label = "Executar  >",
      tabs = {
        {
          name = "Controles",
          items = {
            { label = "Tocar / Pausar", tag = "PLAY",   color = 0x1DB954FF, desc = "Play ou Pause no Spotify agora.", action_label = "Play / Pause  >", on_select = function() enviar_cmd_spotify("playpause", "Spotify: Tocar / Pausar") end },
            { label = "Proxima Musica", tag = ">>",     color = 0x1DB954FF, desc = "Avanca para a proxima faixa.",    action_label = "Proxima  >",      on_select = function() enviar_cmd_spotify("next", "Spotify: Proxima musica >>") end },
            { label = "Musica Anterior",tag = "<<",     color = 0x1DB954FF, desc = "Volta para a faixa anterior.",    action_label = "Anterior  >",     on_select = function() enviar_cmd_spotify("prev", "Spotify: Musica anterior <<") end },
            { label = "Volume +10%",    tag = "VOL +",  color = 0x00F5D4FF, desc = "Aumenta o volume do Spotify.",    action_label = "Volume +  >",     on_select = function() enviar_cmd_spotify("vol_up", "Spotify: Volume +10%") end },
            { label = "Volume -10%",    tag = "VOL -",  color = 0xB967FFFF, desc = "Diminui o volume do Spotify.",    action_label = "Volume -  >",     on_select = function() enviar_cmd_spotify("vol_down", "Spotify: Volume -10%") end },
            { label = "Ver Tocando",    tag = "INFO",   color = 0xFF70A6FF, desc = "Mostra musica e artista atual.",  action_label = "Ver Agora  >",    on_select = function()
              local st, label = ler_musica_spotify()
              if label and st ~= "OFF" then vh.notify("Tocando (" .. tostring(st) .. "): " .. label) else vh.notify("Abra o Spotify no PC!") end
            end },
            { label = "Spotify Web",    tag = "WEB",    color = 0x1DB954FF, desc = "Abre open.spotify.com no PC.",    action_label = "Abrir Web  >",    on_select = function() enviar_cmd_spotify("open_web", "Abrindo open.spotify.com...") end },
          },
        },
        {
          name = "Radio Carro",
          items = {
            {
              label = function() return spotify_auto_mute and "Auto-Mute: ON" or "Auto-Mute: OFF" end,
              tag = "RADIO",
              color = 0xFF1493FF,
              desc = "Silencia radio do carro ao usar Spotify!",
              action_label = "Alternar  >",
              on_select = function()
                spotify_auto_mute = not spotify_auto_mute
                vh.notify(spotify_auto_mute and "Auto-mute ativado!" or "Auto-mute desativado.")
              end,
            },
            { label = "Silenciar Radio", tag = "MUDO", color = 0xFF5A5AFF, desc = "Silencia a radio original do carro.", action_label = "Silenciar  >", on_select = function() silenciar_radio_carro(true); vh.notify("Radio silenciada!") end },
            { label = "Restaurar Radio", tag = "SOM",  color = 0x00F5D4FF, desc = "Liga novamente a radio original.",  action_label = "Restaurar  >", on_select = function() silenciar_radio_carro(false); vh.notify("Radio restaurada!") end },
          },
        },
      },
    },
    -- 9. Armas & Mundo (Arsenal + Municao Infinita + Clima + Horario + Gravidade!)
    {
      label = "Armas & Mundo",
      card = "ui_card_9_armas.png",
      preview = "ui_prev_9_armas.png",
      desc = "Armas, municao infinita, clima, hora e gravidade!",
      action_label = "Equipar / Ativar  >",
      tabs = {
        {
          name = "Armas",
          items = (function()
            local list = build_weapon_items(nil, true)
            table.insert(list, 2, {
              label = function() return inf_ammo and "Municao Inf: ON" or "Municao Inf: OFF" end,
              tag = "INFINITA",
              color = 0x00F5D4FF,
              desc = "Municao e pente infinitos em todas as armas!",
              action_label = "Alternar  >",
              on_select = function()
                inf_ammo = not inf_ammo
                local me = vh.native("PLAYER::PLAYER_PED_ID")
                if me then
                  pcall(vh.native, "WEAPON::VI_SET_PED_INFINITE_AMMO_ALL_WEAPONS", me, inf_ammo)
                  pcall(vh.native, "WEAPON::SET_PED_INFINITE_AMMO_CLIP", me, inf_ammo)
                end
                vh.notify(inf_ammo and "Municao Infinita ATIVADA!" or "Municao normal.")
              end,
            })
            table.insert(list, 3, {
              label = "Recarregar Tudo",
              tag = "MUNICAO",
              color = 0xFFC43DFF,
              desc = "Enche a municao da arma atual.",
              action_label = "Recarregar  >",
              on_select = recarregar_municao_atual,
            })
            return list
          end)(),
        },
        { name = "Pistolas/Revolv", items = build_weapon_items("pistol", false) },
        {
          name = "Armas Esp.",
          items = {
            { label = function() return explosive_ammo and "Tiro Explosivo: ON" or "Tiro Explosivo: OFF" end, tag = "EXPLOSAO", color = 0xFF1493FF, desc = "Suas balas explodem ao atingir o alvo!", action_label = "Alternar  >", on_select = function() explosive_ammo = not explosive_ammo; vh.notify(explosive_ammo and "Tiro Explosivo ATIVADO!" or "Tiro Explosivo desativado.") end },
            { label = function() return fire_ammo and "Municao Fogo: ON" or "Municao Fogo: OFF" end, tag = "INCENDIO", color = 0xFF7300FF, desc = "Tiros colocam fogo nos alvos!", action_label = "Alternar  >", on_select = function() fire_ammo = not fire_ammo; vh.notify(fire_ammo and "Municao de Fogo ATIVADA!" or "Municao de Fogo desativada.") end },
            { label = function() return explosive_melee and "Soco Explosivo: ON" or "Soco Explosivo: OFF" end, tag = "SOCO", color = 0xFFC43DFF, desc = "Seus socos causam explosao!", action_label = "Alternar  >", on_select = function() explosive_melee = not explosive_melee; vh.notify(explosive_melee and "Soco Explosivo ATIVADO!" or "Soco Explosivo desativado.") end },
            { label = function() return gravity_shots and "Gravidade Tiros: ON" or "Gravidade Tiros: OFF" end, tag = "VOAR", color = 0x00F5D4FF, desc = "Tiros arremessam carros e alvos para o alto!", action_label = "Alternar  >", on_select = function() gravity_shots = not gravity_shots; vh.notify(gravity_shots and "Gravidade nos Tiros ATIVADA!" or "Gravidade nos Tiros desativada.") end },
          },
        },
        { name = "Mods Extras", items = carregar_mods_extras_importados() },
        { name = "Rifles",     items = build_weapon_items("rifle", false) },
        { name = "Explosivos", items = build_weapon_items("explos", false) },
        {
          name = "Clima",
          items = {
            { label = "Sol Limpo",   tag = "CLIMA", color = 0xFFC43DFF, desc = "Ceu limpo ensolarado em Leonida!", action_label = "Aplicar  >", on_select = function() definir_clima("AM_Clear", "Sol Limpo") end },
            { label = "Nublado",     tag = "CLIMA", color = 0x7CF6FFFF, desc = "Ceu parcialmente nublado.",        action_label = "Aplicar  >", on_select = function() definir_clima("AM_clouds", "Nublado") end },
            { label = "Encoberto",   tag = "CLIMA", color = 0x95A5A6FF, desc = "Tempo totalmente fechado.",        action_label = "Aplicar  >", on_select = function() definir_clima("AM_OVERCAST", "Encoberto") end },
            { label = "Nevoeiro",    tag = "CLIMA", color = 0xB2BEC3FF, desc = "Neblina densa pelas ruas.",        action_label = "Aplicar  >", on_select = function() definir_clima("AM_Fog", "Nevoeiro") end },
            { label = "Garoa",       tag = "CLIMA", color = 0x74B9FFFF, desc = "Chuva leve tropical.",             action_label = "Aplicar  >", on_select = function() definir_clima("AM_Drizzle", "Garoa") end },
            { label = "Chuva",       tag = "CLIMA", color = 0x0984E3FF, desc = "Chuva forte em Leonida.",          action_label = "Aplicar  >", on_select = function() definir_clima("AM_Rain", "Chuva") end },
            { label = "Tempestade",  tag = "CLIMA", color = 0x6C5CE7FF, desc = "Raios e trovao!",                  action_label = "Aplicar  >", on_select = function() definir_clima("AM_Thunder_Storm", "Tempestade") end },
            { label = "Furacao",     tag = "CLIMA", color = 0xFF1493FF, desc = "Vento extremo e tempestade!",      action_label = "Aplicar  >", on_select = function() definir_clima("AM_Hurricane", "Furacao") end },
            { label = "Areia",       tag = "CLIMA", color = 0xE17055FF, desc = "Tempestade de areia!",             action_label = "Aplicar  >", on_select = function() definir_clima("SandStorm", "Tempestade de Areia") end },
            {
              label = function() return clima_congelado and "Congelar: ON" or "Congelar: OFF" end,
              tag = "TRAVA",
              color = 0x00F5D4FF,
              desc = "Trava o clima atual sem mudar!",
              action_label = "Alternar  >",
              on_select = function()
                clima_congelado = not clima_congelado
                pcall(vh.native, "MISC::_SET_WEATHER_TYPE_FROZEN", clima_congelado)
                vh.notify(clima_congelado and "Clima congelado!" or "Clima liberado.")
              end,
            },
            { label = "Clima Normal", tag = "RESET", color = 0x2ECC71FF, desc = "Volta ao clima automatico do jogo.", action_label = "Restaurar  >", on_select = restaurar_clima_normal },
          },
        },
        {
          name = "Horario",
          items = {
            { label = "Manha 07:00",   tag = "DIA",   color = 0xFFEAA7FF, desc = "Amanhecer em Leonida.", action_label = "07:00  >", on_select = function() definir_hora(7, 0) end },
            { label = "Meio-Dia 12:00",tag = "DIA",   color = 0xFFC43DFF, desc = "Sol forte no topo.",    action_label = "12:00  >", on_select = function() definir_hora(12, 0) end },
            { label = "Por Sol 18:00", tag = "TARDE", color = 0xFF70A6FF, desc = "Visual Vice City neon!",action_label = "18:00  >", on_select = function() definir_hora(18, 0) end },
            { label = "Noite 23:00",   tag = "NOITE", color = 0xB967FFFF, desc = "Luzes neon na cidade.", action_label = "23:00  >", on_select = function() definir_hora(23, 0) end },
            { label = "Hora +1",       tag = "AVANC", color = 0x00F5D4FF, desc = "Avanca 1 hora.",        action_label = "+1 Hora  >", on_select = function() somar_horas(1) end },
            { label = "Hora -1",       tag = "VOLTA", color = 0x7CF6FFFF, desc = "Volta 1 hora.",         action_label = "-1 Hora  >", on_select = function() somar_horas(-1) end },
            {
              label = function() return clock_frozen and "Relogio: TRAV" or "Relogio: LIVE" end,
              tag = "PAUSA",
              color = 0xFF1493FF,
              desc = "Pausa ou libera o relogio do jogo.",
              action_label = "Alternar  >",
              on_select = function()
                clock_frozen = not clock_frozen
                pcall(vh.native, "CLOCK::PAUSE_CLOCK", clock_frozen, false)
                vh.notify(clock_frozen and "Relogio congelado!" or "Relogio normal.")
              end,
            },
            { label = "Vel 1.0x", tag = "TEMPO", color = 0x2ECC71FF, desc = "Velocidade normal do jogo.", action_label = "1.0x  >", on_select = function() definir_velocidade_jogo(1.0) end },
            { label = "Vel 0.5x", tag = "LENTA", color = 0xF1C40FFF, desc = "Camera lenta (50%).",        action_label = "0.5x  >", on_select = function() definir_velocidade_jogo(0.5) end },
            { label = "Vel 0.25x",tag = "MATRIX",color = 0xFF5A5AFF, desc = "Camera super lenta (25%).",  action_label = "0.25x  >", on_select = function() definir_velocidade_jogo(0.25) end },
          },
        },
        {
          name = "Mundo",
          items = {
            { label = "Grav Normal", tag = "FISICA", color = 0x2ECC71FF, desc = "Gravidade padrao da Terra.", action_label = "Aplicar  >", on_select = function() definir_gravidade(0, "Normal") end },
            { label = "Grav Baixa",  tag = "FISICA", color = 0x00F5D4FF, desc = "Pulos e carros mais leves!", action_label = "Aplicar  >", on_select = function() definir_gravidade(1, "Baixa") end },
            { label = "Grav Lua",    tag = "FISICA", color = 0xB967FFFF, desc = "Flutuacao estilo lua!",      action_label = "Aplicar  >", on_select = function() definir_gravidade(2, "Lua") end },
            { label = "Grav Zero",   tag = "FISICA", color = 0xFF1493FF, desc = "Quase sem gravidade!",       action_label = "Aplicar  >", on_select = function() definir_gravidade(3, "Zero") end },
            {
              label = "Menu Avancado",
              tag = "F11",
              color = 0x7CF6FFFF,
              desc = "Abre todos os extras nativos (F11).",
              action_label = "Abrir F11  >",
              close_before = true,
              on_select = function() vh.back() end,
            },
          },
        },
      },
    },
  })
end

vh.on("menu_opened", function()
  vm_open = true
  if hub then hub.close() end
end)

vh.on("menu_closed", function()
  vm_open = false
end)

-- Unico atalho F4:
--   • Jogo aberto -> abre Home 3x3 de Categorias
--   • Dentro de categoria -> volta SEMPRE para a Home 3x3 de Categorias
--   • Na Home 3x3 -> fecha o menu e volta para o jogo
--   • F7 continua 100% livre para camera!
vh.hotkey("F4", function()
  local now = vh.ticks() or 0
  if now - last_f4_tick < 200 then return end
  last_f4_tick = now
  if hub and hub.is_open() then
    hub.back_or_close()
  elseif vm_open then
    return
  elseif hub then
    hub.open()
  else
    root:open()
  end
end)

vh.on_unload(function()
  if hub then pcall(hub.close) end
  pcall(vh.native, "MISC::SET_TIME_SCALE", 1.0)
  pcall(vh.native, "MISC::SET_GRAVITY_LEVEL", 0)
  pcall(vh.native, "CLOCK::PAUSE_CLOCK", false, false)
  parar_voz_contratante()
  pcall(limpar_contrato, false)
  if own_ped then
    pcall(voltar_personagem_original)
  else
    pcall(vh.hold_saves, 0)
  end
  limpar_spawn_anterior()
end)
