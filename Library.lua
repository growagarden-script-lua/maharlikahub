-- Original MAHARLIKAHUB native UI primitives.
local L = {}
L.Palette = {background=Color3.fromRGB(10,13,22), panel=Color3.fromRGB(16,22,37), control=Color3.fromRGB(25,34,50), outline=Color3.fromRGB(32,43,66), accent=Color3.fromRGB(0,229,138), text=Color3.fromRGB(242,246,255), muted=Color3.fromRGB(150,166,196), dark=Color3.fromRGB(10,20,17)}
function L.make(class, props, parent)
    local obj=Instance.new(class)
    for k,v in pairs(props or {}) do obj[k]=v end
    obj.Parent=parent; return obj
end
function L.round(parent,r) return L.make('UICorner',{CornerRadius=UDim.new(0,r or 8)},parent) end
function L.stroke(parent) return L.make('UIStroke',{Color=L.Palette.outline,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},parent) end
function L.label(parent,text,size,props)
    local p={BackgroundTransparency=1,Text=text,TextSize=size or 13,Font=Enum.Font.GothamMedium,TextColor3=L.Palette.text,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true}
    for k,v in pairs(props or {}) do p[k]=v end
    return L.make('TextLabel',p,parent)
end
function L.button(parent,text,props)
    local p={BackgroundColor3=L.Palette.control,BorderSizePixel=0,Text=text,TextSize=12,Font=Enum.Font.GothamMedium,TextColor3=L.Palette.text,AutoButtonColor=true,TextWrapped=true}
    for k,v in pairs(props or {}) do p[k]=v end
    local b=L.make('TextButton',p,parent); L.round(b,6); return b
end
function L.stack(parent,gap) return L.make('UIListLayout',{Padding=UDim.new(0,gap or 6),SortOrder=Enum.SortOrder.LayoutOrder},parent) end
function L.pad(parent,n) return L.make('UIPadding',{PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n),PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n)},parent) end
return L
