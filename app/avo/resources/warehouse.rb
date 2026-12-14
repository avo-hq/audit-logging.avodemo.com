class Avo::Resources::Warehouse < Avo::BaseResource
  # outside_avo off: a restock's entry lists the warehouse it revalues as an impacted record, as the tour shows.
  self.audit_logging = {
    activity: true,
    outside_avo: false
  }

  self.search = {query: -> { query.where("name LIKE ?", "%#{params[:q]}%") }}

  def fields
    panel do
      card do
        field :id, as: :id
        field :name, as: :text
        field :inventory_value, as: :money, currencies: %w[USD], readonly: true,
          help: "Recalculated whenever one of its products changes"
      end

      if Avo::AuditLogging.configuration.enabled?
        sidebar do
          tool Avo::ResourceTools::Timeline
        end
      end
    end

    field :products, as: :has_many
    field :shipments, as: :has_many
    field :purchase_orders, as: :has_many, name: "Incoming orders"
  end
end
