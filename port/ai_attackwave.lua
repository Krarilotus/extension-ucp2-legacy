local writeCode = core.writeCode
local AOBScan = core.AOBScan
local readInteger = core.readInteger

-- /*
-- IMPROVED ATTACKS
-- */
--____NEW CHANGE: ai_attackwave
return {

    init = function(self, config)
        -- 0x524633
        self.ai_attackwave_edit = AOBScan("E8 ? ? ? ? 85 C0 0F 84 70 01 00 00 81 7C 24 2C 14 04 00 00 8B 35 ? ? ? ? 8B 2D")
        -- 0051EF25
        self.ai_attackwave_wallcount_edit = AOBScan("8B 4C 24 18 55 E8 ? ? ? ? 85 C0 0F 85 3B 01 00 00 A1 ? ? ? ? 8D 0C C7 8B 04 8D")
        -- 4D31CD
        self.ai_attackwave_lord_edit = AOBScan("75 49 85 D2 74 45 3D BA 00 00 00 74 3E 8B C2 69 C0 90 04 00 00 0F BF 88 ? ? ? ? 0F BF 80")
    end,

    enable = function(self, config, persistentState)

        local theValue = config.sliderValue or 7

        -- new DefaultHeader("ai_attackwave")
        local walls = self.ai_attackwave_edit + 1 + 4 + readInteger(self.ai_attackwave_edit + 1)
        local buildings = self.ai_attackwave_edit + 0x1C7 + 4 + readInteger(self.ai_attackwave_edit + 0x1C7)
        local towers = self.ai_attackwave_edit + 0x20F + 4 + readInteger(self.ai_attackwave_edit + 0x20F)
        -- Per player 0 to 8: the step of its target cycle and its cycle length,
        -- 0 for the slider value. The steps decide which target class is used,
        -- so they belong to the saved world. Restoring RNG alone cannot
        -- reproduce an attack if they are lost. A save with the single shared
        -- step gives that step to every player.
        local counters = persistentState:allocate('attack-target-cycles', 9 * 4, nil, function(handle)
            if handle:exists('attack-target-cycle.bin') then
                return string.rep(handle:get('attack-target-cycle.bin'), 9)
            end
        end)
        local lengths = core.allocate(9 * 4, true)
        -- Replaces the wall search call of the wall assault target choice. The
        -- call's argument is pushed and ecx holds the search object. In this
        -- frame [esp+0x18] is the assaulting army group, whose owner player
        -- is at +0x2C. A step at or above the player's cycle length starts
        -- the cycle again.
        local hook = core.allocateAssembly([[
            mov edx, dword [esp + 0x18]
            mov edx, dword [edx + 0x2C]
            mov ebx, dword [counters + edx * 4]
            mov edx, dword [lengths + edx * 4]
            test edx, edx
            jnz sized
            mov edx, slider
        sized:
            cmp ebx, edx
            jb ranged
            xor ebx, ebx
        ranged:
            cmp ebx, 4
            jge fortifications
            call walls
            jmp advance
        fortifications:
            cmp ebx, 6
            jge others
            call towers
            jmp advance
        others:
            call buildings
        advance:
            mov edx, dword [esp + 0x14]
            mov edx, dword [edx + 0x2C]
            inc ebx
            mov dword [counters + edx * 4], ebx
            jmp back
        ]], {counters = counters, lengths = lengths, slider = theValue, walls = walls, towers = towers,
            buildings = buildings, back = self.ai_attackwave_edit + 5})
        writeCode(self.ai_attackwave_edit, {core.jmpTo(hook)})
        local code = {
            0xEB, 0x10,  -- skip check if wallpart is taken
        }
        writeCode(self.ai_attackwave_wallcount_edit, code)
        local code = {
            0x90, 0x90, 0x90, 0x90, 0x90,  -- skip check if wallpart is broken
            0x90, 0x90, 0x90, 0x90, 0x90,
            0x90, 0x90, 0x90,
        }
        writeCode(self.ai_attackwave_wallcount_edit + 2 + 0x21, code)
        local code = {
            0x90, 0x90,  -- when a breach happens, send most troops to enemy lord
        }
        writeCode(self.ai_attackwave_lord_edit, code)
        self.cycle = {counters = counters, lengths = lengths, slider = theValue}
    end,

    disable = function(self, config)
        error("not implemented")
    end,

}
