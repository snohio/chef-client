#
# Cookbook:: chef-client
# Recipe:: migrate-node
#

old_server = node['chef']['migrate_node']['old_server_url']
new_server = node['chef']['migrate_node']['new_server_url']
client_rb = platform?('windows') ? 'C:/chef/client.rb' : '/etc/chef/client.rb'

ruby_block 'migrate Chef Infra Server' do
  block do
    content = ::File.read(client_rb)

    if content.match?(/^\s*chef_server_url\s+['"]#{Regexp.escape(old_server)}['"]/)
      updated_content = content.sub(
        /^(\s*chef_server_url\s+)['"]#{Regexp.escape(old_server)}['"]/,
        "\\1'#{new_server}'"
      )

      ::File.write(client_rb, updated_content)
      Chef::Log.info("Updated chef_server_url from '#{old_server}' to '#{new_server}' in #{client_rb}")
    else
      Chef::Log.warn("Expected chef_server_url '#{old_server}' not found in #{client_rb}; skipping migration")
    end
  end
end

ruby_block 'remove migrate-node tag' do
  block do
    node.tags.delete('migrate-node')
    node.save
  end
end