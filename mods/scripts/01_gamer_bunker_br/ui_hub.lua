-- MOD GAMER BUNKER BR — Menu Visual IPTV Neon Lite (F4)
-- Estilo Mod Menu classico limpo: painel SOMENTE na esquerda, meio/direita 100% livres!
-- Nivel 1: Lista de Categorias -> Entra na categoria -> Categorias somem e mostra a lista IPTV de itens!
-- Regra de ouro: Voltar (F4/ESC/Backspace/B/< Voltar) sempre volta para as Categorias antes de fechar!
-- Zero custo de CPU quando fechado (primeira linha do on_frame retorna imediatamente!)

local M = {}

local cats = {}
local hub_open = false
local mode = "home"     -- "home" (lista de categorias) | "category" (lista IPTV de itens)
local home_sel = 1
local cat_idx = 1
local tab_idx = 1
local item_sel = 1
local scroll_idx = 0    -- indice 0-based do primeiro item visivel na lista IPTV
local custom_tab = nil  -- usado pela Busca de Personagem para mostrar resultados na lista!

local owner = nil
local opened_tick = 0
local prev_left = true
local prev_pad = {}
local last_mx, last_my = nil, nil

-- Favoritos persistentes (vh.store)
local favs = {}
local function load_favs()
  pcall(function()
    if vh.store and vh.store.get then
      local saved = vh.store.get("gbbr_favs", {})
      if type(saved) == "table" then favs = saved end
    end
  end)
end
local function save_favs()
  pcall(function()
    if vh.store and vh.store.set then
      vh.store.set("gbbr_favs", favs)
    end
  end)
end
load_favs()

-- Texturas flat (reaproveita os assets ja prontos -> zero peso extra!)
local textures_loaded = false
local tex = {
  sidebar = nil,
  row_idle = nil,
  row_active = nil,
  tab_idle = nil,
  tab_active = nil,
  cursor = nil,
}

-- Painel esquerdo unico (meio e direita da tela 100% limpos!)
local SX, SY, SW, SH = 0.020, 0.028, 0.258, 0.922
local RX = SX + 0.012
local RW = SW - 0.024

-- Nivel 1: 9 categorias dentro da area limpa central de ui_sidebar_bg.png (0.339 .. 0.892)
local CAT_TOP_FRAC = 0.338
local CAT_STEP_FRAC = 0.0615
local CAT_H_FRAC = 0.0545

-- Nivel 2: Cabecalho + Sub-abas + Lista IPTV rolavel
local HDR_Y = SY + SH * 0.330
local HDR_H = 0.040
local TAB_Y = HDR_Y + HDR_H + 0.008
local TAB_H = 0.036
local VIS_TABS = 3
local LIST_TOP_WITH_TABS = TAB_Y + TAB_H + 0.010
local LIST_TOP_NO_TABS = HDR_Y + HDR_H + 0.012
local ITEM_H = 0.040
local ITEM_GAP = 0.0045
local LIST_BOTTOM_LIMIT = SY + SH * 0.892

local BLOCK_KEYS = { "UP", "DOWN", "LEFT", "RIGHT", "W", "A", "S", "D", "Q", "E", "F", "RETURN", "SPACE", "ESCAPE", "BACK" }

local DOT_COLORS = {
  0xFF1493FF, 0xFF7300FF, 0xFF4FD8FF, 0xFFA82EFF, 0xFFC43DFF,
  0xFF5CA8FF, 0xFF70A6FF, 0xFF8C00FF, 0xFF2E88FF,
}

local function safe_tex(name)
  if not name or name == "" then return nil end
  local ok, t = pcall(vh.texture, name)
  if ok and t then return t end
  return nil
end

local function ensure_textures()
  if textures_loaded then return end
  textures_loaded = true
  tex.sidebar = safe_tex("ui_sidebar_bg.png")
  tex.row_idle = safe_tex("ui_row_idle.png")
  tex.row_active = safe_tex("ui_row_active.png")
  tex.tab_idle = safe_tex("ui_tab_idle.png")
  tex.tab_active = safe_tex("ui_tab_active.png")
  tex.cursor = safe_tex("ui_cursor.png")
end

local function eval(v, fallback)
  if type(v) == "function" then
    local ok, res = pcall(v)
    if ok then return res end
    return fallback
  end
  if v == nil then return fallback end
  return v
end

local function trunc(s, max_len)
  s = tostring(s or "")
  if #s <= max_len then return s end
  return string.sub(s, 1, max_len - 2) .. ".."
end

local function inside(m, x, y, w, h)
  return m and m.x >= x and m.x <= x + w and m.y >= y and m.y <= y + h
end

local function pad_edge(p, b)
  local cur = (p and p[b]) and true or false
  local e = cur and not prev_pad[b]
  prev_pad[b] = cur
  return e
end

local function cat_row_rect(i)
  return RX, SY + SH * (CAT_TOP_FRAC + (i - 1) * CAT_STEP_FRAC), RW, SH * CAT_H_FRAC
end

local function tab_bounds(tab_count)
  local shown = math.min(VIS_TABS, tab_count)
  local first = math.max(1, math.min(tab_idx - 1, tab_count - shown + 1))
  return first, first + shown - 1, shown
end

local function tab_pill_rect(slot_idx, shown)
  local arrow_w = 0.017
  local inner_x = RX + arrow_w + 0.002
  local inner_w = RW - 2 * arrow_w - 0.004
  local gap = 0.004
  local tw = (inner_w - gap * (shown - 1)) / shown
  return inner_x + (slot_idx - 1) * (tw + gap), TAB_Y, tw, TAB_H
end

local function list_metrics(has_tabs)
  local top_y = has_tabs and LIST_TOP_WITH_TABS or LIST_TOP_NO_TABS
  local avail = LIST_BOTTOM_LIMIT - top_y
  local vis = math.max(1, math.floor((avail + ITEM_GAP) / (ITEM_H + ITEM_GAP)))
  return top_y, vis
end

local function item_row_rect(top_y, slot_idx)
  local rw = RW - 0.008 -- espaco fino para scrollbar neon
  return RX, top_y + (slot_idx - 1) * (ITEM_H + ITEM_GAP), rw, ITEM_H
end

local function current_cat()
  return cats[cat_idx]
end

local function build_favs_items(cat)
  local out = {}
  local all_tabs = cat and eval(cat.tabs, {}) or {}
  for _, tb in ipairs(all_tabs) do
    if not tb.is_fav_tab then
      local list = eval(tb.items, {})
      for _, it in ipairs(list) do
        if it.fav_id and favs[it.fav_id] then
          out[#out + 1] = it
        end
      end
    end
  end
  if #out == 0 then
    out[1] = {
      label = "Sem favoritos ainda",
      tag = "DICA",
      desc = "Aperte F (ou X) num item p/ favoritar!",
      on_select = function() end,
    }
  end
  return out
end

local function get_tabs_for_cat(cat)
  if custom_tab and cat_idx == custom_tab.cat_idx then
    return { custom_tab }
  end
  if not cat then return {} end
  local raw = eval(cat.tabs, {})
  if type(raw) ~= "table" then return {} end
  return raw
end

local function get_items_for_tab(cat, tb)
  if not tb then return {} end
  if tb.is_fav_tab then return build_favs_items(cat) end
  local list = eval(tb.items, {})
  if type(list) ~= "table" then return {} end
  return list
end

local function clamp_scroll(total, vis)
  if total <= 0 then
    item_sel = 1
    scroll_idx = 0
    return
  end
  if item_sel < 1 then item_sel = 1 end
  if item_sel > total then item_sel = total end
  local max_sc = math.max(0, total - vis)
  if (item_sel - 1) < scroll_idx then
    scroll_idx = item_sel - 1
  elseif (item_sel - 1) >= scroll_idx + vis then
    scroll_idx = item_sel - vis
  end
  if scroll_idx < 0 then scroll_idx = 0 end
  if scroll_idx > max_sc then scroll_idx = max_sc end
end

local function close_hub()
  if not hub_open then return end
  hub_open = false
  if owner then
    pcall(function()
      if vh.input_owner_close then vh.input_owner_close(owner) end
    end)
    owner = nil
  end
end

local function reset_input_edges()
  opened_tick = vh.ticks() or 0
  prev_left = true
  local p = nil
  pcall(function() p = vh.pad() end)
  prev_pad = {}
  if type(p) == "table" then
    for _, k in ipairs({ "up", "down", "left", "right", "a", "b", "x", "lb", "rb" }) do
      prev_pad[k] = p[k] and true or false
    end
  end
  local m = nil
  pcall(function() m = vh.mouse() end)
  last_mx = m and m.x or nil
  last_my = m and m.y or nil
end

local function open_hub(force_home)
  if #cats == 0 then return end
  ensure_textures()
  if force_home then
    mode = "home"
    custom_tab = nil
  end
  if not hub_open then
    hub_open = true
    pcall(function()
      if vh.input_owner then owner = vh.input_owner("gbbr_hub", "") end
    end)
  end
  reset_input_edges()
end

local function enter_category(idx, custom_tab_data)
  local c = cats[idx]
  if not c then return end
  if not custom_tab_data and c.on_open_custom then
    close_hub()
    pcall(c.on_open_custom)
    return
  end
  cat_idx = idx
  home_sel = idx
  tab_idx = 1
  item_sel = 1
  scroll_idx = 0
  custom_tab = custom_tab_data and {
    cat_idx = idx,
    name = custom_tab_data.name or "Resultados",
    items = custom_tab_data.items or {},
  } or nil
  mode = "category"
  ensure_textures()
  if not hub_open then
    hub_open = true
    pcall(function()
      if vh.input_owner then owner = vh.input_owner("gbbr_hub", "") end
    end)
  end
  reset_input_edges()
end

local function back_or_close()
  if not hub_open then return end
  if mode == "category" then
    mode = "home"
    home_sel = cat_idx
    custom_tab = nil
    reset_input_edges()
  else
    close_hub()
  end
end

local function toggle_fav(it)
  if not (it and it.fav_id) then return end
  if favs[it.fav_id] then
    favs[it.fav_id] = nil
    pcall(vh.notify, "Removido dos favoritos: " .. tostring(eval(it.label, "")))
  else
    favs[it.fav_id] = true
    pcall(vh.notify, "Favoritado: " .. tostring(eval(it.label, "")))
  end
  save_favs()
end

local function run_item(it)
  if not it then return end
  if it.close_before then close_hub() end
  if it.on_select then
    local ok, err = pcall(it.on_select)
    if not ok then
      pcall(vh.notify, "Erro: " .. tostring(err))
    end
  end
end

local function draw_outline(x, y, w, h, color)
  if vh.draw.outline then
    vh.draw.outline(x, y, w, h, 0.0022, color)
  else
    vh.draw.rect(x, y, w, 0.0022, color)
    vh.draw.rect(x, y + h - 0.0022, w, 0.0022, color)
    vh.draw.rect(x, y, 0.0014, h, color)
    vh.draw.rect(x + w - 0.0014, y, 0.0014, h, color)
  end
end

local function draw_panel_shell()
  if tex.sidebar then
    vh.draw.image(tex.sidebar, SX, SY, SW, SH)
  else
    vh.draw.rect(SX, SY, SW, SH, 0x180726EA)
    draw_outline(SX, SY, SW, SH, 0xFF1493FF)
    vh.draw.text("GAMER BUNKER BR", SX + SW / 2, SY + 0.055, 0.025, 0xFF1493FF, 1)
    vh.draw.text("MOD MENU v5.3", SX + SW / 2, SY + 0.115, 0.018, 0xFFFFFFFF, 1)
  end
end

-- Substitui o texto da pilula inferior do painel para mostrar descricao / ajuda contextual
local function draw_footer_info(line1, line2)
  local fx, fy, fw, fh = SX + 0.016, SY + SH * 0.903, SW - 0.032, SH * 0.070
  vh.draw.rect(fx, fy, fw, fh, 0x24093AF2)
  draw_outline(fx, fy, fw, fh, 0xB967FFCC)
  if line1 and line1 ~= "" then
    vh.draw.text(trunc(line1, 36), fx + 0.010, fy + fh * 0.16, 0.0135, 0xFFFFFFFF, 0)
  end
  if line2 and line2 ~= "" then
    vh.draw.text(trunc(line2, 40), fx + 0.010, fy + fh * 0.54, 0.0125, 0x00F5D4FF, 0)
  end
end

local function draw_cursor(m)
  if m and m.inside then
    if tex.cursor then
      vh.draw.image(tex.cursor, m.x, m.y, 0.017, 0.030)
    else
      vh.draw.rect(m.x, m.y, 0.008, 0.014, 0xFFFFFFFF)
      vh.draw.rect(m.x + 0.001, m.y + 0.002, 0.005, 0.009, 0xFF1493FF)
    end
  end
end

-- Nivel 1: Apenas o painel esquerdo com as 9 categorias (meio e direita 100% livres!)
local function draw_home()
  draw_panel_shell()
  for i, c in ipairs(cats) do
    local rx, ry, rw, rh = cat_row_rect(i)
    local is_sel = (i == home_sel)
    local rtex = is_sel and tex.row_active or tex.row_idle
    if rtex then
      vh.draw.image(rtex, rx, ry, rw, rh)
    else
      vh.draw.rect(rx, ry, rw, rh, is_sel and 0xFF1493EE or 0x240A38CC)
    end
    local dot_c = is_sel and 0xFFFFFFFF or (DOT_COLORS[i] or 0xFF1493FF)
    vh.draw.rect(rx + 0.008, ry + rh * 0.27, 0.0045, rh * 0.46, dot_c)
    vh.draw.text(trunc(c.label, 24), rx + 0.019, ry + rh * 0.29, 0.0185, is_sel and 0xFFFFFFFF or 0xF3E6FFFF, 0)
    vh.draw.text(">", rx + rw - 0.011, ry + rh * 0.28, 0.019, is_sel and 0xFFFFFFFF or 0xE0BBE4FF, 2)
  end
  local sc = cats[home_sel]
  draw_footer_info(sc and sc.desc or "Escolha uma categoria", "Setas/Enter Abrir  |  F4/ESC Fechar")
end

-- Nivel 2 (IPTV): Categorias somem e aparece a lista limpa de itens dentro do MESMO painel esquerdo!
local function draw_category(cat, tabs, cur_tab, items)
  draw_panel_shell()

  -- 1. Barra de topo com "< Voltar" + nome da categoria + contagem
  vh.draw.rect(RX, HDR_Y, RW, HDR_H, 0x350D57EE)
  draw_outline(RX, HDR_Y, RW, HDR_H, 0xFF1493DD)
  local dot_c = DOT_COLORS[cat_idx] or 0xFF1493FF
  vh.draw.rect(RX + 0.004, HDR_Y + 0.008, 0.004, HDR_H - 0.016, dot_c)
  vh.draw.text("<", RX + 0.014, HDR_Y + 0.009, 0.019, 0xFFFFFFFF, 0)
  local title = custom_tab and (trunc(custom_tab.name, 19)) or trunc(cat.label, 19)
  vh.draw.text(title, RX + 0.028, HDR_Y + 0.010, 0.0175, 0xFFFFFFFF, 0)
  vh.draw.text(tostring(item_sel) .. "/" .. tostring(#items), RX + RW - 0.009, HDR_Y + 0.011, 0.0145, 0x00F5D4FF, 2)

  -- 2. Barra compacta de sub-abas (somente se houver mais de 1 aba)
  local has_tabs = (#tabs > 1)
  if has_tabs then
    local t_first, t_last, shown = tab_bounds(#tabs)
    vh.draw.text("<", RX + 0.004, TAB_Y + 0.008, 0.017, 0xFFFFFFFF, 0)
    for ti = t_first, t_last do
      local slot = ti - t_first + 1
      local tx, ty, tw, th = tab_pill_rect(slot, shown)
      local is_t = (ti == tab_idx)
      local ttex = is_t and tex.tab_active or tex.tab_idle
      if ttex then
        vh.draw.image(ttex, tx, ty, tw, th)
      else
        vh.draw.rect(tx, ty, tw, th, is_t and 0xFF1493EE or 0x2B1045CC)
      end
      vh.draw.text(trunc(tabs[ti].name or "", 9), tx + tw / 2, ty + 0.010, 0.0128, 0xFFFFFFFF, 1)
    end
    vh.draw.text(">", RX + RW - 0.004, TAB_Y + 0.008, 0.017, 0xFFFFFFFF, 2)
  end

  -- 3. Lista IPTV vertical rolavel (meio e direita da tela continuam 100% limpos!)
  local top_y, vis = list_metrics(has_tabs)
  local total = #items
  for slot = 1, vis do
    local idx = scroll_idx + slot
    if idx > total then break end
    local it = items[idx]
    local ix, iy, iw, ih = item_row_rect(top_y, slot)
    local is_sel = (idx == item_sel)
    local rtex = is_sel and tex.row_active or tex.row_idle
    if rtex then
      vh.draw.image(rtex, ix, iy, iw, ih)
    else
      vh.draw.rect(ix, iy, iw, ih, is_sel and 0xFF1493EE or 0x240A38CC)
    end
    local dc = is_sel and 0xFFFFFFFF or (it.color or dot_c)
    vh.draw.rect(ix + 0.006, iy + ih * 0.26, 0.0038, ih * 0.48, dc)

    local lbl = eval(it.label, "")
    local tag_txt = eval(it.tag, "")
    local is_fav = (it.fav_id and favs[it.fav_id]) and true or false
    local right_txt = ""
    if is_fav and tag_txt ~= "" then
      right_txt = "* " .. trunc(tag_txt, 9)
    elseif is_fav then
      right_txt = "*"
    elseif tag_txt ~= "" then
      right_txt = trunc(tag_txt, 10)
    end
    local max_lbl = (right_txt ~= "") and 19 or 27
    vh.draw.text(trunc(lbl, max_lbl), ix + 0.014, iy + ih * 0.27, 0.0158, 0xFFFFFFFF, 0)
    if right_txt ~= "" then
      local rc = is_sel and 0xFFFFFFFF or (is_fav and 0xFFD84DFF or 0xE2C4FFFF)
      vh.draw.text(right_txt, ix + iw - 0.008, iy + ih * 0.30, 0.0122, rc, 2)
    end
  end

  -- 4. Scrollbar neon fina na borda direita da lista
  local sb_x = RX + RW - 0.0045
  local sb_y = top_y
  local sb_h = math.max(0.08, vis * (ITEM_H + ITEM_GAP) - ITEM_GAP)
  vh.draw.rect(sb_x, sb_y, 0.004, sb_h, 0x3A1A56C8)
  local thumb_h = sb_h * math.min(1.0, vis / math.max(1, total))
  local max_sc = math.max(1, total - vis)
  local thumb_y = sb_y + (sb_h - thumb_h) * (total > vis and (scroll_idx / max_sc) or 0)
  vh.draw.rect(sb_x, thumb_y, 0.004, math.max(0.025, thumb_h), 0xFF1493FF)

  -- 5. Rodape contextual com descricao do item selecionado + teclas rapidas
  local sel_it = items[item_sel]
  local desc_line = (sel_it and eval(sel_it.desc, nil)) or eval(cat.status, nil) or cat.desc or ""
  local hint_line = has_tabs
    and "Q/E Aba | F Fav | ESC/F4 Voltar"
    or  "Enter OK | F Fav | ESC/F4 Voltar"
  draw_footer_info(desc_line, hint_line)
end

local function on_frame()
  if not hub_open then return end

  local m = nil
  pcall(function() m = vh.mouse() end)

  for _, k in ipairs(BLOCK_KEYS) do
    pcall(vh.block_input, k)
  end
  pcall(vh.block_input, "pad")
  -- Camera livre: so bloqueia o mouse quando o cursor estiver dentro do painel esquerdo!
  if m and m.x and m.x >= SX and m.x <= (SX + SW) then
    pcall(vh.block_input, "mouse")
  end

  local is_top = true
  if owner and vh.input_is_top then
    local ok_t, tv = pcall(vh.input_is_top, owner)
    if ok_t and tv == false then is_top = false end
  end
  local asking = false
  if vh.asking then
    local ok_a, av = pcall(vh.asking)
    if ok_a and av then asking = true end
  end

  local p = nil
  pcall(function() p = vh.pad() end)
  if type(p) ~= "table" then p = {} end

  local now = vh.ticks() or 0
  local can_act = is_top and not asking and (now - opened_tick > 180)

  local left = m and m.left or false
  local click = left and not prev_left
  local moved = m and (m.x ~= last_mx or m.y ~= last_my) or false
  local wheel = m and tonumber(m.wheel) or 0
  prev_left = left
  if m then last_mx, last_my = m.x, m.y end

  local up_p = pad_edge(p, "up")
  local down_p = pad_edge(p, "down")
  local left_p = pad_edge(p, "left")
  local right_p = pad_edge(p, "right")
  local a_p = pad_edge(p, "a")
  local b_p = pad_edge(p, "b")
  local x_p = pad_edge(p, "x")
  local lb_p = pad_edge(p, "lb")
  local rb_p = pad_edge(p, "rb")

  if mode == "home" then
    if can_act then
      local n = #cats
      local hov = nil
      if m and m.inside then
        for i = 1, n do
          local rx, ry, rw, rh = cat_row_rect(i)
          if inside(m, rx, ry, rw, rh) then
            hov = i
            break
          end
        end
      end
      if hov and moved then home_sel = hov end
      if click and hov then
        home_sel = hov
        enter_category(hov)
      elseif vh.key_pressed("DOWN") or vh.key_pressed("S") or down_p then
        home_sel = (home_sel % n) + 1
      elseif vh.key_pressed("UP") or vh.key_pressed("W") or up_p then
        home_sel = ((home_sel - 2) % n) + 1
      elseif vh.key_pressed("RETURN") or vh.key_pressed("SPACE") or vh.key_pressed("RIGHT") or vh.key_pressed("D") or right_p or a_p then
        enter_category(home_sel)
      elseif vh.key_pressed("ESCAPE") or vh.key_pressed("BACK") or b_p then
        back_or_close()
        return
      end
    end

    if mode == "home" and hub_open then
      draw_home()
      draw_cursor(m)
      return
    elseif mode == "category" and hub_open then
      -- Nao processa input da categoria no mesmo frame em que saiu das Categorias!
      local cat = current_cat()
      local tabs = get_tabs_for_cat(cat)
      if tab_idx > #tabs then tab_idx = 1 end
      local cur_tab = tabs[tab_idx]
      local items = get_items_for_tab(cat, cur_tab)
      local _, vis = list_metrics(#tabs > 1)
      clamp_scroll(#items, vis)
      draw_category(cat, tabs, cur_tab, items)
      draw_cursor(m)
      return
    else
      return
    end

  elseif mode == "category" and hub_open then
    local cat = current_cat()
    local tabs = get_tabs_for_cat(cat)
    if tab_idx > #tabs then tab_idx = 1 end
    local cur_tab = tabs[tab_idx]
    local items = get_items_for_tab(cat, cur_tab)
    local has_tabs = (#tabs > 1)
    local top_y, vis = list_metrics(has_tabs)
    clamp_scroll(#items, vis)

    if can_act then
      -- 1. Mouse: clicar no cabecalho "< Voltar", nas abas ou em um item
      if m and m.inside then
        if click and inside(m, RX, HDR_Y, RW, HDR_H) then
          back_or_close()
          if mode == "home" and hub_open then
            draw_home()
            draw_cursor(m)
          end
          return
        end

        if click and has_tabs then
          if inside(m, RX, TAB_Y, 0.017, TAB_H) then
            tab_idx = ((tab_idx - 2) % #tabs) + 1
            item_sel, scroll_idx = 1, 0
            cur_tab = tabs[tab_idx]
            items = get_items_for_tab(cat, cur_tab)
          elseif inside(m, RX + RW - 0.017, TAB_Y, 0.017, TAB_H) then
            tab_idx = (tab_idx % #tabs) + 1
            item_sel, scroll_idx = 1, 0
            cur_tab = tabs[tab_idx]
            items = get_items_for_tab(cat, cur_tab)
          else
            local t_first, t_last, shown = tab_bounds(#tabs)
            for ti = t_first, t_last do
              local tx, ty, tw, th = tab_pill_rect(ti - t_first + 1, shown)
              if inside(m, tx, ty, tw, th) then
                tab_idx = ti
                item_sel, scroll_idx = 1, 0
                cur_tab = tabs[tab_idx]
                items = get_items_for_tab(cat, cur_tab)
                break
              end
            end
          end
        end

        -- Scroll do mouse sobre a lista
        if wheel ~= 0 and #items > vis then
          local step = wheel > 0 and -2 or 2
          item_sel = math.max(1, math.min(#items, item_sel + step))
          clamp_scroll(#items, vis)
        end

        -- Hover / clique nas linhas da lista IPTV
        local hov_item = nil
        for slot = 1, vis do
          local idx = scroll_idx + slot
          if idx > #items then break end
          local ix, iy, iw, ih = item_row_rect(top_y, slot)
          if inside(m, ix, iy, iw, ih) then
            hov_item = idx
            break
          end
        end
        if hov_item and moved then
          item_sel = hov_item
        end
        if click and hov_item and items[hov_item] then
          item_sel = hov_item
          run_item(items[hov_item])
          if not hub_open then return end
          items = get_items_for_tab(cat, cur_tab)
        end
      end

      -- 2. Teclado / Gamepad
      if vh.key_pressed("Q") or lb_p or (has_tabs and (vh.key_pressed("LEFT") or vh.key_pressed("A") or left_p)) then
        if has_tabs then
          tab_idx = ((tab_idx - 2) % #tabs) + 1
          item_sel, scroll_idx = 1, 0
          cur_tab = tabs[tab_idx]
          items = get_items_for_tab(cat, cur_tab)
        else
          back_or_close()
          if mode == "home" and hub_open then
            draw_home()
            draw_cursor(m)
          end
          return
        end
      elseif vh.key_pressed("E") or rb_p or (has_tabs and (vh.key_pressed("RIGHT") or vh.key_pressed("D") or right_p)) then
        if has_tabs then
          tab_idx = (tab_idx % #tabs) + 1
          item_sel, scroll_idx = 1, 0
          cur_tab = tabs[tab_idx]
          items = get_items_for_tab(cat, cur_tab)
        end
      elseif vh.key_pressed("F") or x_p then
        if items[item_sel] then
          toggle_fav(items[item_sel])
          items = get_items_for_tab(cat, cur_tab)
        end
      elseif vh.key_pressed("DOWN") or vh.key_pressed("S") or down_p then
        if #items > 0 then
          item_sel = (item_sel % #items) + 1
        end
      elseif vh.key_pressed("UP") or vh.key_pressed("W") or up_p then
        if #items > 0 then
          item_sel = ((item_sel - 2) % #items) + 1
        end
      elseif vh.key_pressed("RETURN") or vh.key_pressed("SPACE") or a_p then
        if items[item_sel] then
          run_item(items[item_sel])
          if not hub_open then return end
          items = get_items_for_tab(cat, cur_tab)
        end
      elseif vh.key_pressed("ESCAPE") or vh.key_pressed("BACK") or b_p then
        back_or_close()
        if mode == "home" and hub_open then
          draw_home()
          draw_cursor(m)
        end
        return
      end
    end

    clamp_scroll(#items, vis)
    draw_category(cat, tabs, cur_tab, items)
    draw_cursor(m)
  end
end

function M.setup(list)
  cats = list or {}
  if home_sel > #cats then home_sel = 1 end
  if cat_idx > #cats then cat_idx = 1 end
  textures_loaded = false
end

function M.open()
  open_hub(true)
end

function M.open_category(idx, custom_tab_data)
  enter_category(idx, custom_tab_data)
end

function M.back_or_close()
  back_or_close()
end

function M.close()
  close_hub()
end

function M.is_open()
  return hub_open
end

function M.toggle()
  if hub_open then
    back_or_close()
  else
    open_hub(true)
  end
end

vh.on_frame(on_frame)

return M
