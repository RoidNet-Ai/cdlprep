"""cdlprep's sheet config for the App Store header and search placements.

Colours are the app's own theme constants (road-sign yellow, asphalt); the copy
is the app's own listing title and the first clause of its own short
description; the captures are its own screens. No price, no count.
"""
CONFIG = {
 'template': {'layout': 'measured'},
 'captures': '{root}/test/goldens/{capture}.png',
 'lead': {'en': 1.16, 'ar': 1.34},
 'header_locales': (('ar', 'ar-SA'), ('en', 'en-US'), ('es', 'es-MX')),
 'search_locales': (('ar', 'ar-SA'), ('en', 'en-US'), ('es', 'es-MX')),
 'fonts': {},
 'palette_roles': {},
 'palette_extra': {'cream': (255, 255, 255),      # roadLine
                   'cream_deep': (242, 242, 245), # light ground
                   'terra': (28, 28, 30),         # asphalt
                   'terra_dark': (11, 11, 12),    # asphaltDeep
                   'ink': (28, 28, 30),           # asphalt
                   'sub_ink': (85, 85, 90),       # body on light
                   'sage': (255, 196, 0),         # seed, road-sign yellow
                   'sage_deep': (28, 28, 30),     # chips: asphalt, cream text
                   'sage_pale': (255, 233, 168),  # yellow tint
                   'peach': (255, 196, 0),        # road-sign yellow
                   'butter': (255, 233, 168),
                   'frame': (11, 11, 12)},        # asphaltDeep
 'brand': {},
 'search': {},
 'icon': {'glyph': lambda *a, **k: None, 'span': 0.66, 'lift': 0.02},
}

_AR = {'title': 'almarai/Almarai-ExtraBold.ttf',
       'pill': 'almarai/Almarai-ExtraBold.ttf',
       'sub': 'almarai/Almarai-Bold.ttf', 'body': 'almarai/Almarai-Regular.ttf'}
_LAT = {'title': 'barlow/Barlow-Bold.ttf', 'pill': 'barlow/Barlow-Bold.ttf',
        'sub': 'barlow/Barlow-SemiBold.ttf', 'body': 'barlow/Barlow-SemiBold.ttf'}

_COPY = {
 'ar': ('تحضير CDL 2027', 'اختبار CDL تدريبي للفئتين A و B 2027'),
 'en': ('CDL Prep: Class A & B 2027', 'CDL practice test for Class A & B, air brakes, hazmat'),
 'es': ('CDL Prep: Clase A y B 2027', 'Examen de práctica CDL para Clase A y B, frenos de aire, hazmat'),
}
for _l, (_name, _promise) in _COPY.items():
    CONFIG['fonts'].update({(_l, r): f for r, f in (_AR if _l == 'ar' else _LAT).items()})
    CONFIG['brand'][_l] = (_name, _promise, [])
    CONFIG['search'][_l] = ''
