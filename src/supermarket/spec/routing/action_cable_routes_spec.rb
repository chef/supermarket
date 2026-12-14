require "spec_helper"

describe "Action Cable routes" do
  it "does not mount an unused Action Cable endpoint" do
    expect(get: "/cable").not_to be_routable
  end
end
