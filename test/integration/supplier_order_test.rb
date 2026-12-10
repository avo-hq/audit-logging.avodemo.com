require "test_helper"

class SupplierOrderTest < ActionDispatch::IntegrationTest
  test "the list shows a moved supplier where it was dropped" do
    northwind, * = ["Northwind", "Bluewater", "Kestrel", "Harbor"].map { |name| Supplier.create!(name: name) }
    northwind.insert_at(3)

    post "/visitor", params: {name: "Ana"}
    get "/avo/resources/suppliers"

    assert_equal ["Bluewater", "Kestrel", "Northwind", "Harbor"], css_select("tbody [data-field-id=name]").map { |cell| cell.text.strip }
  end
end
