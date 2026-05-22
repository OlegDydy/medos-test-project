require 'swagger_helper'

RSpec.describe 'admins/sessions', type: :request do
  path '/admin/sign_in' do
    post('Sign in') do
      tags "Admin"

      consumes 'application/json'
      parameter name: 'admin', in: :body, schema: {
        type: :object,
        properties: {
          admin: {
            type: :object,
            properties: {
              email: { type: :string, format: :email },
              password: { type: :string, minLength: 6, maxLength: 128 }
            },
            required: [ 'email', 'password' ]
          }
        },
        required: [ 'admin' ]
      }
      request_body_example value: { admin: { email: 'admin@example.com', password: 'password' } }, name: 'sign_in'

      response 200, 'Success' do
        let(:request_params) { { 'admin' => { email: 'admin@example.com', passwor: 'password' } } }
        run_test!
      end

      response '401', 'Invalid credentials' do
        let(:request_params) { { 'admin' => { email: 'admin@example.com', passwor: 'invalid-password' } } }
        run_test!
      end
    end
  end

  path '/admin/sign_out' do
    delete('Sign out') do
      tags "Admin"

      security [ bearer_auth: [] ]

      response(200, 'success') do
        run_test!
      end
    end
  end
end
