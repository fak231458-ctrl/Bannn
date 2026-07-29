local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Report Tool | Delta",
   LoadingTitle = "Загрузка интерфейса...",
   LoadingSubtitle = "by Delta",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

local Tab = Window:CreateTab("Главная", 4483362458)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local SelectedPlayerName = ""
local ReportCount = 10
local DelayTime = 1
local IsReporting = false

-- Функция сбора реальных игроков на сервере
local function GetPlayerList()
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(list, player.Name)
        end
    end
    if #list == 0 then table.insert(list, "Нет других игроков") end
    return list
end

-- Выпадающий список игроков
local PlayerDropdown = Tab:CreateDropdown({
   Name = "Выберите игрока на сервере",
   Options = GetPlayerList(),
   CurrentOption = {"Нажмите чтобы выбрать"},
   MultipleOptions = false,
   Flag = "PlayerDropdown",
   Callback = function(Option)
      SelectedPlayerName = Option[1]
   end,
})

-- Кнопка ручного обновления списка
Tab:CreateButton({
   Name = "🔄 Обновить список игроков",
   Callback = function()
      PlayerDropdown:Refresh(GetPlayerList())
      Rayfield:Notify({ Title = "Успешно", Content = "Список игроков обновлен!", Duration = 2 })
   end,
})

-- Поле ввода количества
Tab:CreateInput({
   Name = "Количество репортов",
   PlaceholderText = "Введите число (напр. 100)",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
      ReportCount = tonumber(Text) or 10
   end,
})

-- Слайдер задержки
Tab:CreateSlider({
   Name = "Задержка (секунды)",
   Range = {0.1, 5},
   Increment = 0.1,
   Suffix = " сек",
   CurrentValue = 1,
   Flag = "DelaySlider",
   Callback = function(Value)
      DelayTime = Value
   end,
})

-- Запуск отправки
Tab:CreateButton({
   Name = "🚀 Запустить отправку репортов",
   Callback = function()
      local target = Players:FindFirstChild(SelectedPlayerName)
      
      if not target then
         Rayfield:Notify({ Title = "Ошибка", Content = "Игрок не найден или не выбран!", Duration = 3 })
         return
      end

      if IsReporting then
         Rayfield:Notify({ Title = "Ошибка", Content = "Процесс уже идет!", Duration = 3 })
         return
      end

      IsReporting = true
      Rayfield:Notify({ 
         Title = "Старт", 
         Content = "Отправка репортов на " .. target.Name, 
         Duration = 3 
      })

      task.spawn(function()
         local count = 0
         for i = 1, ReportCount do
            if not IsReporting or not Players:FindFirstChild(target.Name) then break end
            
            pcall(function()
               Players:ReportAbuse(target, "Cheating/Exploiting", "Rule violation")
            end)
            
            count = count + 1
            task.wait(DelayTime)
         end

         Rayfield:Notify({ 
            Title = "Готово", 
            Content = "Отправлено запросов: " .. count, 
            Duration = 4 
         })
         IsReporting = false
      end)
   end,
})

-- Остановка
Tab:CreateButton({
   Name = "⛔ Остановить",
   Callback = function()
      IsReporting = false
      Rayfield:Notify({ Title = "Стоп", Content = "Отправка остановлена", Duration = 2 })
   end,
})

