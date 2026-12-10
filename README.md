# VideoTube — Android starter project

React + Vite + Capacitor + Supabase. Интерфейс включает главную ленту, Shorts-демо, раздел прямых эфиров, библиотеку/плейлисты, настройки темы, профиль, базовый видеоплеер с закрытием X и сворачиванием в мини-плеер.

## Подключение Supabase
1. Скопируйте `.env.example` в `.env`.
2. Заполните `VITE_SUPABASE_URL` (Project URL без `/rest/v1/`) и `VITE_SUPABASE_ANON_KEY` (Publishable key `sb_publishable_...`). Никогда не используйте Secret/service_role key в клиентском приложении.
3. В Supabase SQL Editor выполните `supabase/002_youtube_features.sql` один раз. Скрипт добавляет таблицы плейлистов, эфиров, настроек и типы видео; старые таблицы не удаляет.

## GitHub
Загрузите содержимое архива в новый репозиторий. В Settings → Secrets and variables → Actions добавьте `VITE_SUPABASE_URL` и `VITE_SUPABASE_ANON_KEY`. Workflow `.github/workflows/android.yml` соберёт debug APK при push в `main` или вручную через Actions.

## Сборка локально
`npm install && npm run build && npx cap add android && npx cap sync android`
Затем `cd android && ./gradlew assembleDebug`. APK: `android/app/build/outputs/apk/debug/app-debug.apk`.

## Важно о готовности функций
Это стартовая версия интерфейса и интеграции, а не полный клон YouTube. Shorts сейчас демонстрационный экран, плейлисты и настройки пока локальные UI, а прямые эфиры требуют отдельного провайдера live-видео (например, Cloudflare Stream) и серверной выдачи stream credentials. Перед публичным запуском нужны полноценные политики безопасности, обработка жалоб/модерация, ограничения загрузок, фоновые задачи и тестирование. Видеофайлы в публичном Supabase bucket доступны всем по URL.
