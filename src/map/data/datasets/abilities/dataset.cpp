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

#include "data/datasets/abilities/dataset.h"

#include "data/datasets/abilities/yaml.h"
#include "data/yaml/read.h"

#include <fmt/format.h>

#include <algorithm>
#include <cmath>
#include <stdexcept>
#include <unordered_set>
#include <utility>
#include <variant>

namespace xi::data::datasets::abilities
{

namespace
{

auto toTargetType(const xi::ActionTarget targets, const std::string_view name) -> xi::TargetType
{
    constexpr std::array mapping{
        std::pair{ xi::ActionTarget::Self, xi::TargetType::Self },
        std::pair{ xi::ActionTarget::Pet, xi::TargetType::Pet },
        std::pair{ xi::ActionTarget::Party, xi::TargetType::PlayerParty },
        std::pair{ xi::ActionTarget::Alliance, xi::TargetType::PlayerAlliance },
        std::pair{ xi::ActionTarget::Friendly, xi::TargetType::Player },
        std::pair{ xi::ActionTarget::Hostile, xi::TargetType::Enemy },
        std::pair{ xi::ActionTarget::Dead, xi::TargetType::PlayerDead },
    };

    auto result  = xi::TargetType::None;
    auto pending = targets;
    for (const auto& [target, type] : mapping)
    {
        if ((targets & target) != xi::ActionTarget::None)
        {
            result |= type;
            pending = pending & ~target;
        }
    }

    if (pending != xi::ActionTarget::None)
    {
        throw std::runtime_error(fmt::format("{} has an unsupported target", name));
    }

    return result;
}

} // namespace

auto Dataset::decode(const std::string_view text) -> Records
{
    const auto document = yaml::read<YamlDocument>(text);

    Records                        records;
    std::unordered_set<uint16>     ids;
    std::unordered_set<xi::Recast> chargedRecasts;

    for (const auto& [jobName, group] : document.abilities)
    {
        const auto job = yaml::resolveEnum(yaml::EnumToken<xi::Job>{ jobName });
        for (const auto& [name, source] : group)
        {
            yaml::verifyNamedMapEntry<xi::JobAbility>(name, source.id);
            if (!ids.insert(source.id).second)
            {
                throw std::runtime_error(fmt::format("duplicate ability id {}", source.id));
            }

            AbilityData record{
                .Id        = static_cast<xi::JobAbility>(source.id),
                .Name      = name,
                .Job       = job,
                .Level     = source.level.value_or(0),
                .Target    = xi::TargetType::Self,
                .Range     = source.range.value_or(0.0f),
                .Category  = yaml::resolveEnum(source.category, xi::ActionCategory::AbilityFinish),
                .Animation = source.animation,
                .CastTime  = std::chrono::milliseconds{ std::llround(source.cast_time.value_or(0.0) * 1000.0) },
                .Message   = yaml::resolveEnum(source.message),
                .Recast    = source.recast.value_or(0),
                .RecastId  = static_cast<xi::Recast>(source.recast_id.value_or(0)),
                .Merit     = yaml::resolveEnum(source.merit),
                .AddType   = yaml::resolveFlags(source.add_type),
                .Content   = yaml::resolveEnum(source.content),
            };

            if (source.target)
            {
                record.Target = toTargetType(shared::toTargets(*source.target, fmt::format("{} target", name)), name);
            }

            if (source.aoe)
            {
                record.Aoe         = shared::toAoe(*source.aoe);
                const auto* sphere = std::get_if<AoeSphereData>(&record.Aoe->Shape);
                if (!sphere || sphere->Origin != xi::SphereOrigin::Caster)
                {
                    throw std::runtime_error(fmt::format("{} aoe must be a sphere around the caster", name));
                }
            }

            if (source.enmity)
            {
                record.CE = source.enmity->cumulative.value_or(0);
                record.VE = source.enmity->volatile_.value_or(0);
            }

            if (source.charges)
            {
                AbilityCharges charges{ .RecastId = record.RecastId };
                if (const auto& recastId = source.charges->recast_id)
                {
                    charges.RecastId = static_cast<xi::Recast>(*recastId);
                }

                if (!chargedRecasts.insert(charges.RecastId).second)
                {
                    throw std::runtime_error(fmt::format("{} cannot add charges to recast {}, which already has them", name, charges.RecastId));
                }

                for (const auto& tier : source.charges->tiers)
                {
                    if (!charges.Tiers.empty() && tier.level <= charges.Tiers.back().Level)
                    {
                        throw std::runtime_error(fmt::format("{} charge tiers must go up in level", name));
                    }

                    charges.Tiers.emplace_back(AbilityChargeTier{
                        .Level      = tier.level,
                        .MaxCharges = tier.max,
                        .ChargeTime = tier.time,
                        .Merit      = yaml::resolveEnum(tier.merit),
                    });
                }

                record.Charges = std::move(charges);
            }

            records.emplace_back(std::move(record));
        }
    }

    std::ranges::sort(records, {}, &AbilityData::Id);
    return records;
}

} // namespace xi::data::datasets::abilities
