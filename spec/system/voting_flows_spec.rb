require 'rails_helper'

RSpec.describe "VotingFlow", type: :system do
  before do
    driven_by(:rack_test) # Using rack_test for speed in this assignment, can be swapped for selenium
    @event = Event.create!(
      billetto_id: 'browser-test-1',
      title: 'Awesome Browser Event',
      start_date: Time.current + 2.days,
      description: 'See it in the browser!'
    )
  end

  it "shows 'Sign In' button for guests on homepage" do
    visit root_path
    expect(page).to have_button('Sign In')
  end

  it "restricts voting for guests on the event page by prompting to sign in" do
    visit event_path(@event)
    expect(page).not_to have_button('Upvote')
    expect(page).not_to have_button('Downvote')
    expect(page).to have_button('Sign In to Vote')
  end

  it "allows an authenticated user to upvote" do
    allow_any_instance_of(Authenticated).to receive(:current_user_id).and_return('user_browser_123')
    allow_any_instance_of(Authenticated).to receive(:user_signed_in?).and_return(true)

    visit root_path

    click_on 'Awesome Browser Event'

    click_button 'Upvote'

    expect(page).to have_content('Vote recorded!')
    expect(page).to have_content('Net Votes: 1')
  end
end
