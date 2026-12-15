# frozen_string_literal: true

Pagopar::Engine.routes.draw do
  resources :notifications, only: :create
end
