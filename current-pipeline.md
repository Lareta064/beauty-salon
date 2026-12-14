## Pipeline разработки проекта

---

### 🎨 Дизайн (делается один раз)

```
/design-direction-init   — анализ референсов → docs/design/direction.md
/design-system-init      — дизайн-система → prototypes/ui-design-system.html
/prototype-init          — HTML-прототипы страниц → prototypes/*.html
/prototype-map-init      — карта прототипов → docs/product/prototype-map.md
```

---

### 📋 Продукт (делается один раз)

```
/spec-init              — описание продукта + backlog фич
                        → product-overview.md + features.md
```

---

### 🔄 Цикл разработки (повторяется для каждой фазы)

```
/phase-init              — планируем фазу → docs/📝 phases/phase-N.md

  /task-init             — создаём TASK.md для таска
  «Реализуй задачу из TASK.md»  — агент реализует
  Проверяем DoD вручную

  /task-init             — следующий таск (если есть)
  «Реализуй задачу из TASK.md»
  Проверяем DoD вручную

/phase-report-init       — фиксируем итоги фазы → phase-N-report.md
```

↑ повторить для следующей фазы

---

### 📓 Конец рабочей сессии

```
/dev-log-update          — запись в журнал → docs/dev-log.md
```
