-- Optional provider hooks (send / kill / is_ready) for panes that live outside
-- Neovim, e.g. a Rex pane.
local terminal = require("vibe.terminal")

local function fake_provider(overrides)
  local noop = function() end
  return vim.tbl_extend("force", {
    setup = noop,
    open = noop,
    close = noop,
    simple_toggle = noop,
    focus_toggle = noop,
    get_active_bufnr = function()
      return nil
    end,
    is_available = function()
      return true
    end,
  }, overrides or {})
end

describe("vibe.terminal provider hooks", function()
  it("_payload bracket-pastes when forced and appends the submit CR", function()
    assert.equals("\27[200~@a.lua\27[201~", terminal._payload("@a.lua", false, true))
    assert.equals("hi\r", terminal._payload("hi", true, false))
    assert.equals("\27[200~a\nb\27[201~\r", terminal._payload("a\r\nb", true, false))
  end)

  it("send_to_terminal delegates to provider.send with the raw payload", function()
    local got
    terminal.setup({
      provider = fake_provider({
        send = function(payload)
          got = payload
          return true
        end,
      }),
    })
    assert.is_true(terminal.send_to_terminal("@a.lua", { submit = false, paste = true }))
    assert.equals("\27[200~@a.lua\27[201~", got)
  end)

  it("send_to_terminal reports failure when provider.send returns false", function()
    terminal.setup({ provider = fake_provider({
      send = function()
        return false
      end,
    }) })
    assert.is_false(terminal.send_to_terminal("x"))
  end)

  it("kill delegates to provider.kill", function()
    local killed = false
    terminal.setup({ provider = fake_provider({
      kill = function()
        killed = true
      end,
    }) })
    assert.is_true(terminal.kill())
    assert.is_true(killed)
  end)

  it("is_channel_ready delegates to provider.is_ready", function()
    terminal.setup({ provider = fake_provider({
      is_ready = function()
        return true
      end,
    }) })
    assert.is_true(terminal.is_channel_ready())
    terminal.setup({ provider = fake_provider({
      is_ready = function()
        return false
      end,
    }) })
    assert.is_false(terminal.is_channel_ready())
  end)
end)
