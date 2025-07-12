class CreateChatMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :chat_messages do |t|
      t.string :session_id
      t.text :content
      t.string :role

      t.timestamps
    end
  end
end
