# Jekyll sites

`uids_footer.rb` adds the UIDS footer to a Jekyll site (used by the DSPS
CollectionBuilder ports) as a `{% uids_footer %}` Liquid tag.

## Adding a site

1. Add the repo to the matrix in `.github/workflows/sync-to-dependents.yml`
   with `target-path: _includes/uids` and `plugin-path: _plugins`. The next
   sync copies `uids_footer.rb` into `_plugins/` and the footer files from
   `docs/_includes/` into `_includes/uids/`.
2. In the site's page layout, put `{% uids_footer %}` where the footer belongs,
   usually just before the closing `</body>` scripts, after the site's own footer.
3. Build and check the footer, including keyboard focus and a phone-width view.

The comment at the top of `uids_footer.rb` explains what it changes and why.
Sites don't need GitHub Pages' safe mode: they must allow custom plugins (the
Reclaim deploy workflow builds with plain `jekyll build`).
