require 'rails_helper'

RSpec.describe SearchAndGenerateJob, type: :job do
  let(:suggestion) { create(:suggestion, :generate) }

  it "posts data to the remote host" do
    stub_request(
      :post,
      "http://example.com/songs/search_and_generate"
    ).to_return(status: 200, body: "", headers: {})

    SearchAndGenerateJob.perform_now(suggestion)

    expect(WebMock).to have_requested(:post,
      /songs\/search_and_generate/)
  end
end
