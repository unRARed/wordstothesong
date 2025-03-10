class Presenter
  attr_reader :record, :collection, :data

  def initialize(record: nil, collection: [], data: {})
    @record = record
    @collection = collection
    @data = data
  end
end
