require "test_helper"

class ChatRestockTest < ActionDispatch::IntegrationTest
  test "a restock run from the chat is one audit entry, with the stock movement and the warehouse as impacted records" do
    product = Avo::AuditLogging.disabled do
      warehouse = Warehouse.create!(name: "East Depot")
      Product.create!(name: "Pixel 9", description: "A phone.", quantity: 3, manufacturer: "Google",
        category: "Phones", price_cents: 79_900, warehouse: warehouse)
    end
    post "/visitor", params: {name: "Ana"}
    visitor = User.find_by!(first_name: "Ana")
    chat = Avo::Ai::Chat.create!(user: visitor)
    # What the chat's run_action tool stores for "Restock this product" (lib/fake_llm.rb), for the visitor's Run.
    proposal = chat.pending_writes.create!(user: visitor, action: "run_action", resource: "Product",
      payload: {"action" => "Avo::Actions::Restock", "record_ids" => [product.id.to_s], "fields" => {"units" => 25}})

    post "/avo/chats/#{chat.id}/pending_writes/#{proposal.id}/confirm"

    assert_equal 28, product.reload.quantity
    restock = Avo::AuditLogging::Activity.sole
    assert_equal ["Avo::Actions::Restock", product], [restock.activity_class, restock.primary_pivot.record]
    assert_equal [product.stock_movements.sole, product.warehouse], restock.chained_pivots.map(&:record)
  end
end
