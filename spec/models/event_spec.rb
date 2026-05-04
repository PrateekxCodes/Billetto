require 'rails_helper'

RSpec.describe Event, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:billetto_id) }
    it { is_expected.to validate_uniqueness_of(:billetto_id) }

    it 'is invalid if start_date is in the past' do
      event = Event.new(title: 'Test', start_date: 1.day.ago, billetto_id: '123')
      expect(event).not_to be_valid
      expect(event.errors[:start_date]).to include("can't be in the past")
    end
  end
end
