require "tmpdir"

RSpec.describe(Mdextab) do
  def render(markdown)
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        File.write("input.md", markdown)
        converter = described_class::Mdextab.new({ debug: false }, "input.md", "output.md")
        begin
          converter.parse({})
        ensure
          converter.post_process
        end
        File.read("output.md")
      end
    end
  end

  it "has a version number" do
    expect(Mdextab::VERSION).not_to(be_nil)
  end

  it "leaves prose and a leading colon outside a table intact" do
    markdown = "Before\n:plain text\nAfter\n"
    expect(render(markdown)).to(eq(markdown))
  end

  it "groups adjacent cells into rows and preserves table and cell attributes" do
    markdown = <<~MD
      <table class="prices">
      :th scope="col">Item
      ::th>Price
      :りんご
      ::class="amount">100
      :みかん
      ::80
      </table>
    MD
    expected = <<~HTML
      <table class="prices">
      <tbody>
      <tr>
      <th scope="col">
      Item</th>
      <th>
      Price</th>
      </tr>
      <tr>
      <td>
      りんご</td>
      <td class="amount">
      100</td>
      </tr>
      <tr>
      <td>
      みかん</td>
      <td>
      80</td>
      </tr>
      </tbody>
      </table>
    HTML
    expect(render(markdown)).to(eq(expected))
  end

  it "preserves line breaks in regular data cells" do
    expect(render("<table>\n:one\ntwo\n</table>\n")).to(include("<td>\none\ntwo</td>"))
  end

  it "joins continuation lines without breaks in condensed data cells" do
    markdown = "*Scompact\n<table>\n:one\n\ntwo\n</table>\n*Ecompact\n"
    expect(render(markdown)).to(include("<td>onetwo</td>"))
  end
end
