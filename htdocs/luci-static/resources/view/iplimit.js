'use strict';
'require view';
'require form';

return view.extend({
	render: function() {
		var m, s, o;

		m = new form.Map('iplimit',
			_('LAN IP Bandwidth Limit'),
			_('Limit upload and download speeds per LAN IPv4 address or CIDR subnet using native nftables (fw4). ' +
			  'Note: If Software/Hardware Flow Offloading is enabled in Firewall settings, offloaded flows may bypass these rules.'));

		s = m.section(form.NamedSection, 'global', 'global', _('Global Settings'));
		s.anonymous = false;
		s.addremove = false;

		o = s.option(form.Flag, 'enabled', _('Enable IP Limiter'));
		o.rmempty = false;

		s = m.section(form.GridSection, 'rule', _('IP Limit Rules'));
		s.addremove = true;
		s.anonymous = true;
		s.sortable = true;

		o = s.option(form.Flag, 'enabled', _('Enabled'));
		o.default = '1';
		o.editable = true;
		o.rmempty = false;

		o = s.option(form.Value, 'comment', _('Remark'));
		o.placeholder = _('Device name');

		o = s.option(form.Value, 'ip', _('IPv4 / CIDR'));
		o.datatype = 'or(ip4addr, cidr4)';
		o.placeholder = '192.168.1.100';
		o.rmempty = false;

		o = s.option(form.Value, 'download', _('Download (Mbit/s)'));
		o.datatype = 'uinteger';
		o.placeholder = '10';
		o.description = _('0 = unlimited');
		o.default = '0';

		o = s.option(form.Value, 'upload', _('Upload (Mbit/s)'));
		o.datatype = 'uinteger';
		o.placeholder = '5';
		o.description = _('0 = unlimited');
		o.default = '0';

		return m.render();
	}
});
