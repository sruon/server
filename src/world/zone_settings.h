/*
===========================================================================

  Copyright (c) 2025 LandSandBoat Dev Teams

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

#include <common/cbasetypes.h>

#include "data/datasets/zones/settings/dataset.h"
#include "data/enums/zone.h"
#include "data/enums/zone_misc.h"
#include "data/loader.h"
#include <common/database.h>
#include <common/ipp.h>
#include <common/logging.h>

#include <common/types/hash_map.h>

#include <ranges>
#include <set>
#include <vector>

class ZoneSettings final
{
private:
    struct ZoneSettingsEntry final
    {
        xi::ZoneId   zoneid{};
        IPP          ipp{};
        xi::ZoneMisc misc{};
    };

public:
    ZoneSettings()
    {
        const auto rset = db::preparedStmt("SELECT zoneid, zoneip, zoneport FROM zone_settings");
        if (!rset)
        {
            ShowCriticalFmt("Error loading zone settings from DB");
            throw std::runtime_error("Message Server: Failed to load zone settings from database");
        }

        // Keep track of the zones, as well as a list of unique ip / port combinations.
        std::set<IPP> mapEndpointSet;
        std::set<IPP> yellMapEndpointSet;
        std::set<IPP> assistMapEndpointSet;

        while (rset->next())
        {
            const uint64 ip   = str2ip(rset->get<std::string>("zoneip"));
            const uint64 port = rset->get<uint64>("zoneport");

            ZoneSettingsEntry zone_settings{};
            zone_settings.zoneid = rset->get<xi::ZoneId>("zoneid");
            zone_settings.ipp    = IPP(ip, port);
            if (const auto* settings = xi::data::datasets::zones::settings::find(zone_settings.zoneid))
            {
                zone_settings.misc = settings->Misc;
            }

            mapEndpointSet.insert(zone_settings.ipp);

            if ((zone_settings.misc & xi::ZoneMisc::Yell) != xi::ZoneMisc::None)
            {
                yellMapEndpointSet.insert(zone_settings.ipp);
            }

            if ((zone_settings.misc & xi::ZoneMisc::Assist) != xi::ZoneMisc::None)
            {
                assistMapEndpointSet.insert(zone_settings.ipp);
            }

            zoneSettingsMap_[zone_settings.zoneid] = zone_settings;
        }

        std::ranges::copy(mapEndpointSet, std::back_inserter(mapEndpoints_));
        std::ranges::copy(yellMapEndpointSet, std::back_inserter(yellMapEndpoints_));
        std::ranges::copy(assistMapEndpointSet, std::back_inserter(assistMapEndpoints_));
    }

    // TODO: Properly encapsulate this
    // private:
    HashMap<xi::ZoneId, ZoneSettingsEntry> zoneSettingsMap_;
    std::vector<IPP>                       mapEndpoints_;
    std::vector<IPP>                       yellMapEndpoints_;
    std::vector<IPP>                       assistMapEndpoints_;
};
