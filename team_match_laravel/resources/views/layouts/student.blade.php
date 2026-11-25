<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>{{ $title ?? 'TeamMatch - Portal Kolaborasi Mahasiswa PJBL' }}</title>
    
    <!-- Inter Font -->
    <link rel="icon" type="image/png" href="{{ asset('logon.png') }}">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    
    <!-- Lucide Icons CDN -->
    <script src="https://unpkg.com/lucide@latest"></script>
    
    <!-- Styles -->
    @vite(['resources/css/app.css', 'resources/js/app.js'])
    @livewireStyles
</head>
<body>
    {{ $slot }}

    @livewireScripts
    <script>
        let _lucideRaf = null;
        function refreshIcons() {
            if (_lucideRaf) {
                cancelAnimationFrame(_lucideRaf);
            }
            _lucideRaf = requestAnimationFrame(() => {
                _lucideRaf = null;
                if (window.lucide) {
                    window.lucide.createIcons();
                }
            });
        }
        document.addEventListener('DOMContentLoaded', refreshIcons);
        document.addEventListener('livewire:navigated', refreshIcons);
        document.addEventListener('livewire:initialized', () => {
            refreshIcons();
            Livewire.hook('commit', ({ succeed }) => {
                succeed(() => {
                    refreshIcons();
                });
            });
        });
    </script>
</body>
</html>
