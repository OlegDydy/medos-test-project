require 'swagger_helper'

RSpec.describe 'users/sessions', type: :request do
  path '/api/v1/sign_in' do

    post('Sign in') do
      tags "Auth"

      consumes 'application/json'
      parameter name: 'user', in: :body, schema: {
        type: :object,
        properties: {
          user: {
            type: :object,
            properties: {
              email: { type: :string, format: :email },
              password: { type: :string, minLength: 6, maxLength: 128 }
            },
            required: [ 'email', 'password' ]
          }
        },
        required: [ 'user' ]
      }
      request_body_example value: { user: { email: 'user@example.com', password: 'password' } }, name: 'sign_in'

      response 200, 'Success' do
        let(:request_params) { { 'user' => { email: 'user@example.com', passwor: 'password' } } }
        run_test!
      end

      response '401', 'Invalid credentials' do
        let(:request_params) { { 'user' => { email: 'user@example.com', passwor: 'invalid-password' } } }
        run_test!
      end
    end
  end

  path '/api/v1/sign_out' do

    delete('Sign out') do
      tags "Auth"

      security [ bearer_auth: [] ]

      response(200, 'success') do
        run_test!
      end
    end
  end
end
