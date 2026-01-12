# frozen_string_literal: true

require 'observer'

# Order class
class Order
  include Observable
  attr_reader :status, :user_email, :user_phone

  def initialize(user_email, user_phone)
    @user_email = user_email
    @user_phone = user_phone
    @status = 'pending'
  end

  def confirm!
    return if @status == 'confirmed'

    @status = 'confirmed'
    changed
    notify_observers(:confirmed, self)
  end
end

# Interface for observers
class OrderObserver
  def initialize(observable)
    observable.add_observer(self)
  end
end

# Sends out emails on confirmed orders
class EmailAgent < OrderObserver
  def update(event, order)
    return unless event == :confirmed

    puts "Email sent to #{order.user_email}"
  end
end

# Sends out SMSs on confirmed orders
class SmsAgent < OrderObserver
  def update(event, order)
    return unless event == :confirmed

    puts "SMS sent to #{order.user_phone}"
  end
end

# Updates on confirmed orders
class DashboardChangeDispatcher < OrderObserver
  def update(event, _order)
    return unless event == :confirmed

    puts 'Dashboard updated'
  end
end

order = Order.new('john.smith@gmail.com', '+917727989923')
EmailAgent.new order
SmsAgent.new order
DashboardChangeDispatcher.new order
order.confirm!
