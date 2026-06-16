--!nocheck
local UserInputService = game:GetService("UserInputService")
export type UserInputConnections = {
    InputBegan : RBXScriptConnection,
    InputEnded : RBXScriptConnection,
    InputChanged : RBXScriptConnection,
}
export type InputCategory = {
    [string] : InputCategory,
    Connections : UserInputConnections, 
    IsActive : boolean,
}
local function DeepActivate(Input : InputCategory, IsActive: boolean, Nest: number)
    if Nest > 0 then
        rawset(Input, "IsActive", IsActive)
    end
    for Key, ChildInput in Input do
        if tostring(ChildInput) ~= "InputCategory" then
            continue
        end
        DeepActivate(ChildInput, IsActive, Nest + 1)
    end
end
local function DeepDisconnect(Input : InputCategory, Nest: number)
    if Nest > 0 then
        for Type, Connection in Input.Connections do
            Connection:Disconnect()
            Input.Connections[Type] = nil
        end
    end
    for Key, ChildInput in Input do
        if tostring(ChildInput) ~= "InputCategory" then
            continue
        end
        DeepDisconnect(ChildInput, Nest + 1)
        rawset(Input, Key, nil)
    end
end
local CategoryMetatable = {
    __newindex = function(self, Key, Value)
        if Key == "IsActive" then
            DeepActivate(self, Value, 0)
        end
    end,
    __tostring = function(self)
        return "InputCategory"
    end,
}
local Container : {[string] : InputCategory} = {}
local Module = {
    Container = Container,
}
function Module.AddInputCategory(Input : InputCategory, Events : {[string] : (Input : InputObject, GPE : boolean) -> nil}, Name: string)
    Input[Name] = setmetatable({
        Connections = {
            InputBegan = UserInputService.InputBegan:Connect(function(Input, GPE)
                if GPE then return end
                Events["InputBegan"](Input, GPE)
            end),
            InputEnded = UserInputService.InputEnded:Connect(function(Input, GPE)
                if GPE then return end
                Events["InputEnded"](Input, GPE)
            end),
            InputChanged = UserInputService.InputChanged:Connect(function(Input, GPE)
                if GPE then return end
                Events["InputChanged"](Input, GPE)    
            end),
        }    
    }, CategoryMetatable);
end
function Module.DestroyInputCategory(Input: InputCategory)
    DeepDisconnect(Input, 0)
end
function Module.GetInputCategory(Path : string) : InputCategory
    local SplitPath = string.split(Path, "/")
    local Temp = Container
    for _, InputName in SplitPath do
        Temp = Temp[InputName]
    end
    return Temp
end
return Module
