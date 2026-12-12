DynamicMarketSettingsEvent = {}
local DynamicMarketSettingsEvent_mt = Class(DynamicMarketSettingsEvent, Event)

InitEventClass(DynamicMarketSettingsEvent, "DynamicMarketSettingsEvent")

function DynamicMarketSettingsEvent.emptyNew()
    return Event.new(DynamicMarketSettingsEvent_mt)
end

function DynamicMarketSettingsEvent.new(isRequest, values)
    local self = DynamicMarketSettingsEvent.emptyNew()
    self.isRequest = isRequest == true
    values = values or {}
    self.mode = values.mode or 2
    self.dailyRecalcMode = values.dailyRecalcMode or 1
    self.vanillaModeState = values.vanillaModeState or 1
    self.stationThresholdState = values.stationThresholdState or 2
    self.stationPercentState = values.stationPercentState or 2
    return self
end

function DynamicMarketSettingsEvent:writeStream(streamId, connection)
    streamWriteBool(streamId, self.isRequest)
    streamWriteUInt8(streamId, self.mode)
    streamWriteUInt8(streamId, self.dailyRecalcMode)
    streamWriteUInt8(streamId, self.vanillaModeState)
    streamWriteUInt8(streamId, self.stationThresholdState)
    streamWriteUInt8(streamId, self.stationPercentState)
end

function DynamicMarketSettingsEvent:readStream(streamId, connection)
    self.isRequest = streamReadBool(streamId)
    self.mode = streamReadUInt8(streamId)
    self.dailyRecalcMode = streamReadUInt8(streamId)
    self.vanillaModeState = streamReadUInt8(streamId)
    self.stationThresholdState = streamReadUInt8(streamId)
    self.stationPercentState = streamReadUInt8(streamId)
    self:run(connection)
end

function DynamicMarketSettingsEvent:getValues()
    return {
        mode = self.mode,
        dailyRecalcMode = self.dailyRecalcMode,
        vanillaModeState = self.vanillaModeState,
        stationThresholdState = self.stationThresholdState,
        stationPercentState = self.stationPercentState
    }
end

function DynamicMarketSettingsEvent:run(connection)
    local settings = DynamicMarket ~= nil and DynamicMarket.settings or nil
    if settings == nil then
        return
    end

    if connection:getIsServer() then
        settings:applyRemoteValues(self:getValues())
        return
    end

    if self.isRequest then
        connection:sendEvent(DynamicMarketSettingsEvent.new(false, settings:getValues()))
        return
    end

    local user = g_currentMission ~= nil and g_currentMission.userManager ~= nil and g_currentMission.userManager:getUserByConnection(connection) or nil
    if user == nil or user:getIsMasterUser() ~= true then
        connection:sendEvent(DynamicMarketSettingsEvent.new(false, settings:getValues()))
        return
    end

    settings:applyRemoteValues(self:getValues())
    settings:saveSettings()
    g_server:broadcastEvent(DynamicMarketSettingsEvent.new(false, settings:getValues()), false)
end
