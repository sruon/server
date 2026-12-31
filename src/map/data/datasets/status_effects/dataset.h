/*
===========================================================================

  Copyright (c) 2026 LandSandBoat Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#pragma once

#include "common/cbasetypes.h"
#include "common/timer.h"
#include "common/types/hash_map.h"
#include "data/enums/effect_overwrite.h"
#include "data/enums/element.h"
#include "data/enums/status_effect.h"
#include "data/enums/status_effect_flag.h"
#include "enums/msg_std.h"

#include <string>
#include <string_view>

namespace xi::data
{

// Defaults are the values an effect id with no YAML entry gets.
struct StatusEffectData
{
    xi::StatusEffect     Id{};
    std::string          Name{};
    xi::StatusEffectFlag Flags{};
    xi::StatusEffect     ExclusionGroup{}; // Landing removes every other effect in the same group. Examples: En- spells, Spikes.
    xi::StatusEffect     Negative{};       // The new effect can only land if this one is weaker. Example: Haste, Slow
    xi::EffectOverwrite  Overwrite{ xi::EffectOverwrite::EqualHigher };
    xi::StatusEffect     Block{};  // If this effect is on the target, the new one does not land. Example: Lullaby with Sleep I
    xi::StatusEffect     Remove{}; // Always removed when the new effect lands
    xi::Element          Element{};
    timer::duration      MinDuration{}; // Example: Stun cannot last less than 1 second
    uint16               SortKey{};     // Display order for the player
    MsgStd               WearOffMessageId{ MsgStd::EffectWearsOff };
};

using StatusEffects = HashMap<xi::StatusEffect, StatusEffectData>;

} // namespace xi::data

namespace xi::data::datasets::status_effects::wire
{

struct Document;

}

namespace xi::data::datasets::status_effects
{

struct Dataset
{
    using Records      = StatusEffects;
    using YamlDocument = wire::Document;

    static constexpr std::string_view kDataPath{ "status_effects" };
    static constexpr std::string_view kTitle{ "Status Effects" };
    static constexpr std::string_view kDescription{ "Status effects and their overwrite, block, and removal rules." };

    static auto decode(std::string_view text) -> Records;
};

} // namespace xi::data::datasets::status_effects
