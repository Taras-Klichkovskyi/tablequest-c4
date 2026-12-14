# TableQuest — модель C4 (ЛР № 8, ПІС)

- `workspace.dsl` — модель і подання (Structurizr DSL)
- `docs/adr/` — архітектурні рішення ADR-01…ADR-04
- `diagrams/` — PNG-експорт подань зі Structurizr разом із легендою (Context, Containers, Components, UC15, Deployment)

## Перегляд і експорт у Structurizr local

```bash
docker pull structurizr/structurizr
# з каталогу репозиторію (Windows PowerShell: ${PWD})
docker run -it --rm -p 8080:8080 -v "$(pwd)":/usr/local/structurizr structurizr/structurizr local
# відкрити http://localhost:8080

# перевірка синтаксису
docker run -it --rm -v "$(pwd)":/usr/local/structurizr structurizr/structurizr validate -workspace /usr/local/structurizr/workspace.dsl
```

Точні параметри команд `validate` і `export` звірте з https://docs.structurizr.com/local та https://docs.structurizr.com/export.
PNG/SVG зручно зберегти з браузера (кнопка експорту на кожному поданні) у каталог `diagrams/`.


## Як отримано зображення

Модель розібрано й відрендерено в Structurizr (вебредактор https://playground.structurizr.com, світла тема, автоматичне компонування); кожне подання експортовано в PNG, під діаграмою додано легенду (key) цього ж подання.
