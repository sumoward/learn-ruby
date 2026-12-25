# 6. Saved HTML with Nokogiri

**Read:** [`parser.rb`](../lib/book_bargain_hunter/parser.rb) and [`listings.html`](../examples/listings.html).

```ruby
def text(node, selector)
  found = node.at_css(selector)&.text&.strip
  found.nil? || found.empty? ? nil : found
end
```

**Takeaways:** `doc.css("article.listing, .listing")` selects all matching
listing nodes; `node.at_css(".title")` selects the first matching descendant.
`node["data-language"]` reads an HTML attribute. Each `&.` skips its call
when the receiver is `nil`, so an absent optional author is fine. Nokogiri has
native code: the repo's bundle and installed gem declare it as a dependency,
but running the source against CSV or JSON doesn't load it. The HTML code
rescues `LoadError` and explains how to install it.

**Try it:**

1. Copy `examples/listings.html` to a temporary `.html` file and delete
   Jane Eyre's author element. Run the CLI on your copy and check that the
   book still appears with an empty author column.
2. Delete that book's `.title` element and run again. Trace why a missing
   title skips the row while a missing author does not.
