workspace "TableQuest" "Модель C4 системи організації клубу настільних рольових ігор і супроводу кампаній (ЛР № 8)" {

    !impliedRelationships false

    model {
        // Особи - основні актори ЛР № 6 (ST-01...ST-05 ЛР № 1)
        player = person "Гравець" "Подає заявку з персонажем, переглядає стан персонажа, предмети й доступні записи кампанії"
        gm = person "Ведучий (GM)" "Розглядає заявки, вносить і підтверджує результати сесій, керує видимістю записів"
        author = person "Автор сценарію" "Створює кампанії, описує сюжетні гілки та умови їх відкриття"
        coord = person "Координатор клубу" "Призначає ролі, формує групи, планує сесії"
        invMgr = person "Відповідальний за інвентар" "Підбирає комплекти, фіксує видачу й повернення"

        // Зовнішні системи - другорядні актори ЛР № 6 (ES-01, ES-02 ЛР № 1)
        telegram = softwareSystem "Telegram Bot API" "Доставляє учасникам нагадування й повідомлення через бота клубу" "External"
        drive = softwareSystem "Хмарне сховище файлів" "Зберігає файли сценаріїв, карти й роздаткові матеріали (Google Drive API)" "External"

        scb = softwareSystem "TableQuest" "Кампанії, персонажі, сесії, клубний інвентар і наступність стану кампанії з розмежуванням видимості" {
            web = container "Веб-застосунок" "Адаптивний інтерфейс для всіх ролей: кампанії, заявки, календар слотів, планування, інвентар, результати сесій" "TypeScript, React (SPA)" "Browser"
            api = container "TableQuest API" "Логіка всіх прецедентів, автентифікація й авторизація, транзакційне оновлення стану кампанії" "Java 21, Spring Boot 3" {
                group "Шар представлення" {
                    secFilter = component "Фільтр безпеки" "Автентифікує учасника за сесією, перевіряє ролі та право редагування кампанії (UC-01, QR-04, CON-01)" "Spring Security"
                    campaignCtl = component "Контролер кампаній і заявок" "REST-ендпоінти ролей, кампаній, гілок, заявок, груп, записів і персонажів (UC-02...UC-08, UC-16, UC-17)" "Spring Web MVC"
                    sessionCtl = component "Контролер сесій та інвентарю" "REST-ендпоінти календаря слотів, планування сесій і обліку комплектів (UC-09...UC-13)" "Spring Web MVC"
                    resultCtl = component "Контролер результатів" "REST-ендпоінти чернетки, перевірки, зведення й підтвердження результатів (UC-14, UC-15)" "Spring Web MVC"
                }
                group "Шар застосунку й домену" {
                    campaignMod = component "Модуль кампаній і учасників" "Учасники, ролі, кампанії, сценарій, заявки, персонажі, видимість записів (UC-01...UC-08, UC-16, UC-17)" "Java-пакет, Spring @Service"
                    planning = component "Керування плануванням" "Сценарій планування: перевірка групи й параметрів, створення сесії (UC-09)" "Java-пакет, Spring @Service"
                    slotSvc = component "Сервіс доступності слоту" "Перевіряє приміщення, сесії й відмітки доступності учасників; календар вільних слотів (UC-10, FR-21*, FR-22*)" "Java-пакет, Spring @Service"
                    inventoryMod = component "Модуль інвентарю" "Підбір вільних комплектів без перетину інтервалів, видача й повернення (UC-11...UC-13, FR-10)" "Java-пакет, Spring @Service"
                    resultsMgr = component "Керування результатами" "Перевірка чернетки й підтвердження результатів однією транзакцією (UC-14, UC-15, QR-02)" "Java-пакет, Spring @Service"
                }
                group "Шар інфраструктури" {
                    repos = component "Репозиторії MariaDB" "Реалізують ІРепозиторійСесій, ІРепозиторійУчасників, ІРепозиторійРезультатів і репозиторії інших агрегатів (патерн Repository)" "Spring Data JPA, Hibernate"
                    notifyAdapter = component "Адаптер сповіщень" "Реалізує ІСповіщення: записує подію в таблицю вихідних повідомлень у транзакції прецедента (патерн Adapter, ADR-02)" "Java, Spring Data JPA"
                    fileAdapter = component "Адаптер файлового сховища" "Реалізує ІСховищеФайлів: завантажує файли сценарію й повертає посилання (UC-04, патерн Adapter)" "Java, Google API Client"
                }
            }
            worker = container "Обробник сповіщень" "Надсилає нагадування за 24 год і повідомлення з таблиці вихідних повідомлень з повторними спробами; прив'язує чати Telegram до учасників" "Java 21, Spring Boot 3 (фоновий процес)"
            db = container "База даних tablequest" "22 таблиці ЛР № 4 (разом із member_availability) і таблиця вихідних повідомлень notification_outbox" "MariaDB 10.11" "Database"
        }

        // Рівень 1 - системний контекст (без технологій)
        player -> scb "Подає заявки, переглядає персонажа та записи кампанії"
        gm -> scb "Розглядає заявки, вносить і підтверджує результати сесій"
        author -> scb "Створює кампанії й описує сюжетні гілки"
        coord -> scb "Призначає ролі, формує групи, планує сесії"
        invMgr -> scb "Підбирає комплекти, фіксує видачу й повернення"
        scb -> telegram "Надсилає нагадування й повідомлення учасникам"
        scb -> drive "Зберігає файли сценаріїв і отримує посилання"
        telegram -> player "Доставляє нагадування про сесії й повідомлення про результати"
        telegram -> gm "Доставляє повідомлення про нові заявки"

        // Рівень 2 - контейнери
        player -> web "Подає заявки, переглядає персонажа" "HTTPS"
        gm -> web "Підтверджує результати, керує видимістю" "HTTPS"
        author -> web "Описує кампанії та гілки" "HTTPS"
        coord -> web "Планує сесії, формує групи" "HTTPS"
        invMgr -> web "Обліковує комплекти" "HTTPS"
        web -> api "Викликає REST API з сесійним cookie" "JSON/HTTPS"
        api -> db "Читає й записує дані прецедентів" "JDBC/TCP (SQL)"
        api -> db "Додає події сповіщень у таблицю вихідних повідомлень" "JDBC/TCP (SQL)" "Async"
        api -> drive "Завантажує файли сценаріїв" "JSON/HTTPS (Drive API)"
        worker -> db "Отримує події й сесії для нагадувань, позначає доставку, зберігає chat_id" "JDBC/TCP (SQL)" "Async"
        worker -> telegram "Надсилає повідомлення й отримує оновлення бота" "JSON/HTTPS (Bot API)"

        // Рівень 3 - компоненти TableQuest API
        web -> secFilter "Надсилає запити з сесійним cookie" "JSON/HTTPS"
        secFilter -> campaignCtl "Передає запит про кампанії й заявки"
        secFilter -> sessionCtl "Передає запит про сесії та інвентар"
        secFilter -> resultCtl "Передає запит ведучого про результати"
        secFilter -> repos "Читає обліковий запис і ролі"
        campaignCtl -> campaignMod "Викликає сценарії кампаній і заявок"
        sessionCtl -> planning "Викликає планування сесії"
        sessionCtl -> inventoryMod "Викликає підбір і облік комплектів"
        resultCtl -> resultsMgr "Викликає перевірку й підтвердження"
        planning -> slotSvc "Перевіряє доступність слоту (include UC-10)"
        planning -> repos "Зберігає сесію"
        slotSvc -> repos "Читає сесії та відмітки доступності"
        inventoryMod -> repos "Читає резерви, зберігає видачі"
        campaignMod -> repos "Читає й зберігає кампанії, заявки, персонажів"
        campaignMod -> fileAdapter "Передає файли гілки"
        campaignMod -> notifyAdapter "Реєструє сповіщення про нову заявку"
        resultsMgr -> repos "Читає чернетку, зберігає підтверджені результати"
        resultsMgr -> notifyAdapter "Реєструє сповіщення про підтверджені результати"
        repos -> db "Читає й записує дані" "JDBC/TCP (SQL)"
        notifyAdapter -> db "Додає подію в таблицю вихідних повідомлень" "JDBC/TCP (SQL)" "Async"
        fileAdapter -> drive "Завантажує файли, отримує посилання" "JSON/HTTPS (Drive API)"

        // Розгортання
        prod = deploymentEnvironment "Production" {
            deploymentNode "Пристрій учасника" "" "Смартфон або ПК, сучасний веб-браузер" {
                webInst = containerInstance web
            }
            deploymentNode "VPS клубу" "" "Ubuntu Server 24.04 LTS, 2 vCPU, 4 ГБ RAM" {
                proxy = infrastructureNode "Зворотний проксі" "TLS (Let's Encrypt), роздача статичних файлів SPA, маршрутизація /api" "nginx"
                backup = infrastructureNode "Резервне копіювання" "Щоночі створює дамп бази й копіює його за межі VPS" "cron, mariadb-dump"
                deploymentNode "Docker Engine" "" "Docker Engine, Docker Compose, restart: unless-stopped" {
                    deploymentNode "Контейнер api" "" "Docker, Eclipse Temurin JRE 21" {
                        apiInst = containerInstance api
                    }
                    deploymentNode "Контейнер worker" "" "Docker, Eclipse Temurin JRE 21" {
                        workerInst = containerInstance worker
                    }
                    deploymentNode "Контейнер mariadb" "" "Docker, MariaDB 10.11, том даних на диску VPS" {
                        dbInst = containerInstance db
                    }
                }
            }
        }
        webInst -> proxy "Завантажує SPA й надсилає запити до API" "HTTPS, порт 443"
        proxy -> apiInst "Передає запити /api" "HTTP, порт 8080"
        backup -> dbInst "Створює щоденний дамп бази" "mariadb-dump, TCP 3306"
    }

    views {
        systemContext scb "Context" "Діаграма системного контексту TableQuest" {
            include *
            autoLayout lr
        }

        container scb "Containers" "Діаграма контейнерів TableQuest" {
            include *
            // зв'язки Telegram -> особи показано на діаграмі контексту
            exclude relationship==telegram->player
            exclude relationship==telegram->gm
            autoLayout tb
        }

        component api "Components" "Діаграма компонентів контейнера TableQuest API" {
            include *
            autoLayout tb
        }

        dynamic scb "UC15" "Динамічна діаграма UC-15 «Підтвердити результати сесії»" {
            gm -> web "Обирає сесію з чернеткою результатів"
            web -> api "Запитує чернетку, перевірку й зведення змін"
            api -> db "Читає чернетку результатів і зміни"
            gm -> web "Явно підтверджує результати"
            web -> api "Надсилає підтвердження результатів"
            api -> db "В одній транзакції оновлює квести, персонажів, фракції, статус результатів і додає подію в outbox"
            worker -> db "Отримує подію та chat_id учасників групи"
            worker -> telegram "Надсилає повідомлення про підтверджені результати"
            telegram -> player "Доставляє повідомлення"
            autoLayout lr
        }

        deployment scb prod "Deployment" "Діаграма розгортання, середовище Production" {
            include *
            // запити від браузера проходять через зворотний проксі
            exclude relationship==webInst->apiInst
            autoLayout lr
        }

        styles {
            element "Element" {
                color #ffffff
            }
            element "Person" {
                shape Person
                background #08427b
            }
            element "Software System" {
                background #1168bd
            }
            element "External" {
                background #8b8b8b
            }
            element "Container" {
                background #438dd5
            }
            element "Browser" {
                shape WebBrowser
            }
            element "Database" {
                shape Cylinder
            }
            element "Component" {
                background #85bbf0
                color #000000
            }
            element "Deployment Node" {
                background #ffffff
                color #000000
            }
            element "Infrastructure Node" {
                background #e5e5e5
                color #000000
            }
            relationship "Relationship" {
                style dashed
            }
            relationship "Async" {
                style dotted
            }
        }
    }
}
