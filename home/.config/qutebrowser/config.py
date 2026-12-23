config.load_autoconfig(False)

c.content.blocking.enabled = True
c.content.blocking.method = 'both'   # 'adblock', 'hosts', or 'both'

c.content.blocking.adblock.lists = [
    'https://easylist.to/easylist/easylist.txt',
    'https://easylist.to/easylist/easyprivacy.txt',
    'https://secure.fanboy.co.nz/fanboy-annoyance.txt',
    'https://github.com/uBlockOrigin/uAssets/raw/master/filters/filters.txt',
    'https://github.com/uBlockOrigin/uAssets/raw/master/filters/annoyances.txt',
    'https://github.com/uBlockOrigin/uAssets/raw/master/filters/badware.txt',
    'https://github.com/uBlockOrigin/uAssets/raw/master/filters/privacy.txt',
    'https://github.com/uBlockOrigin/uAssets/raw/master/filters/resource-abuse.txt',
    'https://github.com/uBlockOrigin/uAssets/raw/master/filters/unbreak.txt',
]

# Optional: extra host-based list
c.content.blocking.hosts.lists = [
    'https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts',
]

# Never block these (useful when a site breaks)
c.content.blocking.whitelist = []

# dwm palette
bg, bg2, bg3, fg, fg2, accent = '#000000', '#222222', '#444444', '#888888', '#cfcfcf', '#A3BE8C'
c.fonts.default_family = 'JetBrainsMono NF'
c.fonts.default_size = '10pt'
c.colors.webpage.preferred_color_scheme = 'dark'
c.colors.statusbar.normal.bg = bg
c.colors.statusbar.normal.fg = fg
c.colors.statusbar.insert.bg = accent
c.colors.statusbar.insert.fg = bg
c.colors.statusbar.command.bg = bg
c.colors.statusbar.command.fg = fg2
c.colors.statusbar.url.fg = fg2
c.colors.statusbar.url.success.https.fg = accent
c.colors.statusbar.progress.bg = accent
c.colors.tabs.bar.bg = bg
c.colors.tabs.even.bg = bg
c.colors.tabs.even.fg = fg
c.colors.tabs.odd.bg = bg
c.colors.tabs.odd.fg = fg
c.colors.tabs.selected.even.bg = bg2
c.colors.tabs.selected.even.fg = accent
c.colors.tabs.selected.odd.bg = bg2
c.colors.tabs.selected.odd.fg = accent
c.colors.completion.fg = fg
c.colors.completion.even.bg = bg
c.colors.completion.odd.bg = bg
c.colors.completion.category.bg = bg2
c.colors.completion.category.fg = fg2
c.colors.completion.item.selected.bg = accent
c.colors.completion.item.selected.fg = bg
c.colors.completion.item.selected.border.top = accent
c.colors.completion.item.selected.border.bottom = accent
c.colors.completion.match.fg = accent
c.colors.hints.bg = accent
c.colors.hints.fg = bg

# mobile view: toggle with :mobile, ,m, or mmenu > mobile
mobile_ua = 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Mobile Safari/537.36'
default_ua = c.content.headers.user_agent
mobile_zoom = '300%'
c.aliases['mobile'] = (
    f"config-cycle -t content.headers.user_agent '{default_ua}' '{mobile_ua}' ;; "
    f"config-cycle -t zoom.default '{c.zoom.default}' '{mobile_zoom}' ;; reload"
)
config.bind(',m', 'mobile')

# adblock toggle: :adblock, ,a, or mmenu > adblock
c.aliases['adblock'] = 'config-cycle -t content.blocking.enabled ;; reload'
config.bind(',a', 'adblock')
