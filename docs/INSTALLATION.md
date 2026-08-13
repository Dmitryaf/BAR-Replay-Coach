# Установка BAR Replay Coach

## Требования

- Windows PowerShell 5.1 или PowerShell 7+;
- установленный Beyond All Reason.

Виджет можно установить независимо от карты, фракции и порядка строительства. Пока анализ работает только для replay на `Ravaged Remake v1.2` за Cortex, где первой фабрикой была Cortex Bot Lab (`corlab`). В других случаях виджет покажет `unsupported` и не будет делать выводы.

Откройте BAR launcher и выберите **Open install directory**. Полученный каталог нужно передать в `-BarDataDir`.

## Установка или обновление

Выполните из корня репозитория:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass `
  -File ".\scripts\install.ps1" `
  -BarDataDir "C:\path\to\Beyond-All-Reason"
```

Повторный запуск обновляет BAR Replay Coach и удаляет только известные устаревшие файлы предыдущих версий. Другие пользовательские виджеты и неизвестные файлы сохраняются.

## Выбор игрока

Создайте в каталоге данных BAR файл `LuaUI/Config/bar_replay_coach.lua`:

```lua
return {
    targetTeamID = 0,
}
```

Замените `0` на `teamID` нужного игрока. Если команда не выбрана или недоступна, панель покажет список в формате `teamID=player`. После изменения файла перезагрузите LuaUI или заново откройте replay.

## Получение отчёта

1. Откройте replay и оставьте скорость воспроизведения `1x`.
2. Через Widget Selector (`F11`) включите **BAR Replay Coach**.
3. Проверьте выбранного игрока и состояние `analyzing`.
4. Досмотрите replay до конца или выполните `/luaui replaycoach report`.
5. Запомните или запишите предложенную цель до выхода из replay.

Краткая копия отчёта записывается в `infolog.txt`. Команды `/luaui replaycoach hide` и `/luaui replaycoach show` скрывают и возвращают панель без остановки анализа.

## Проверка репозитория

Для разработки нужны Node.js, npm и совместимая с Lua 5.1 команда `lua`:

```powershell
npm.cmd run check
```

## Удаление

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass `
  -File ".\scripts\uninstall.ps1" `
  -BarDataDir "C:\path\to\Beyond-All-Reason"
```

Скрипт удаляет только файлы, принадлежащие BAR Replay Coach, и сохраняет пользовательский `LuaUI/Config/bar_replay_coach.lua`.

## Ручная установка

Если скрипт запустить невозможно, скопируйте виджет и рабочие модули из `scripts/production-files.psd1` в каталоги BAR `LuaUI/Widgets` и `LuaUI/Include/bar_replay_coach`. Этот файл является единственным списком поставки.

## Решение проблем

- `unsupported_mode`: открыт обычный матч, а не replay.
- `team_not_selected`: создайте файл настройки и выберите команду из списка панели.
- `team_unavailable`: указана отсутствующая команда или Gaia.
- `unsupported`: этот replay пока не поддерживается. Виджет установлен правильно, но не будет делать выводы.
- `temporarily_unavailable`: необходимые данные BAR временно недоступны.
- Отчёт не появился автоматически: выполните `/luaui replaycoach report` до закрытия replay.
