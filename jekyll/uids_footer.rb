# frozen_string_literal: true

# {% uids_footer %}: the University of Iowa Libraries (UIDS) branding footer.
#
# For Jekyll sites (the DSPS CollectionBuilder ports). The sync-to-dependents
# workflow copies this file into the site's _plugins/ and the footer files
# (docs/_includes/) into its _includes/uids/. Edit them here, not in a site.
# A site's layout places the footer with {% uids_footer %}.
#
# The tag adapts the synced files at build time, the way the Omeka plugin
# (ui-libraries/omeka-uids-footer) does at run time:
#
# - The footer sits in a declarative shadow root (<template shadowrootmode>),
#   so no site CSS reaches it and its CSS reaches nothing else. No JavaScript
#   is needed for it to render.
# - uids-headfoot.css sizes everything in rem assuming a 10px root font size;
#   most sites use 16px, so rem values become px (x10). :root becomes :host.
# - Its @import of Roboto and Zilla Slab is moved to a page-level <link>,
#   because fonts declared inside a shadow root don't load.
# - Its inline copyright-year script can't see into the shadow root, so the
#   year is filled in at build time and refreshed by a small script outside.
# - The host is position:relative with z-index 1 so themes with a fixed
#   background (Twenty Seventeen's front-page header image) can't cover it.
# - uids-headfoot.css has no focus outline, so FOCUS_CSS adds the ports'
#   keyboard focus ring (3px solid, 2px offset; WCAG 2.4.7 / 2.4.13).
module UidsFooter
  class Tag < Liquid::Tag
    SCRIPT = %r{<script\b[^>]*>.*?</script>}m.freeze
    IMPORT = /@import\s+url\(([^)]*)\)\s*;?/.freeze
    FOCUS_CSS = 'a:focus-visible{outline:3px solid #fff;outline-offset:2px}'.freeze

    def render(context)
      site = context.registers[:site]
      dir = File.join(site.source, '_includes', 'uids')
      html = File.read(File.join(dir, 'uids-footer.html'))
      css = File.read(File.join(dir, 'uids-headfoot.css'))

      fonts = css.scan(IMPORT).flatten.map { |u| u.delete(%q('")) }
      css = css.gsub(IMPORT, '')
               .gsub(/:root\b/, ':host')
               .gsub(/(\d*\.?\d+)rem\b/) { format('%gpx', (Regexp.last_match(1).to_f * 10).round(3)) }
      year = Time.now.year.to_s
      html = html.gsub(SCRIPT, '')
                 .sub(%r{<span id="copyright-year"></span>}, %(<span id="copyright-year">#{year}</span>))

      out = +''
      fonts.each { |u| out << %(<link rel="stylesheet" href="#{u}">\n) }
      out << %(<div class="uids-footer-host" style="position:relative;z-index:1"><template shadowrootmode="open"><style>#{css}#{FOCUS_CSS}</style>\n)
      out << html.strip
      out << %(\n</template></div>\n)
      out << '<script>(function(){var h=document.querySelector(".uids-footer-host");' \
             'var y=h&&h.shadowRoot&&h.shadowRoot.getElementById("copyright-year");' \
             "if(y){y.textContent=new Date().getFullYear();}})();</script>\n"
      out
    end
  end
end

Liquid::Template.register_tag('uids_footer', UidsFooter::Tag)
