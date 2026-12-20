// SPDX-License-Identifier: GPL-2.0-only
// easymesh HAL backend for Realtek rtw89 (RTL9617C / PT1570-H10-CU)
// 移植件：加入 select_hal() 探测，替代 generic_hal 兜底。
// 实测标识（1570）：driver=rtw89_8192xbe(2.4G,pci 10EC:0192) / rtw89_8852ce(5G,pci 10EC:C852)
'use strict';

import { readfile, access, basename, realpath } from 'fs';
import { cursor } from 'uci';

function infer_band(s) {
	const b = lc('' + (s?.band || ''));
	if (b == '6g' || b == '6ghz')
		return '6g';
	if (b == '5g' || b == '5ghz')
		return '5g';
	if (b == '2g' || b == '2.4g' || b == '2ghz')
		return '2g';
	const hw = lc('' + (s?.hwmode || ''));
	if (index(hw, 'a') >= 0 || +(s?.channel || 0) > 14)
		return '5g';
	return '2g';
}

function annotate_triband_5g(radios) {
	const idx5 = [];
	for (let i = 0; i < length(radios); i++) {
		if (radios[i].band == '5g')
			push(idx5, i);
	}
	if (length(idx5) < 2)
		return radios;
	for (let k = 0; k < length(idx5); k++) {
		const r = radios[idx5[k]];
		const ch_num = +(r.channel || 0);
		const is_high = (ch_num >= 100) || (ch_num == 0 && k > 0);
		r.subband = is_high ? '5gh' : '5gl';
		r.supported_channels = is_high ?
			[ 'auto', '149', '157', '161', '165' ] :
			[ 'auto', '36', '40', '44', '48' ];
	}
	return radios;
}

export default {
	name: 'rtw89',

	match: function(phy_path) {
		const drv = basename(realpath(`${phy_path}/device/driver`) || '');
		return index(drv, 'rtw89') == 0;
	},

	probe_radios: function() {
		const uci = cursor();
		const radios = [];
		uci.load('wireless');
		uci.foreach('wireless', 'wifi-device', (s) => {
			const band = infer_band(s);
			const max_ht = (band == '5g') ?
				[ 'HE20', 'HE40', 'HE80', 'HE160', 'VHT80', 'VHT40', 'HT40' ] :
				[ 'HE20', 'HE40', 'HT20', 'HT40' ];
			const chans = (band == '5g') ?
				[ 'auto', '36', '40', '44', '48', '149', '153', '157', '161', '165' ] :
				[ 'auto', '1', '6', '11', '3', '9' ];
			push(radios, {
				section: s['.name'],
				driver: 'rtw89',
				band: band,
				subband: band,
				channel: s.channel || 'auto',
				htmode: s.htmode || (band == '5g' ? 'HE80' : 'HE40'),
				txpower: +(s.txpower || 20),
				disabled: s.disabled == '1',
				supported_htmodes: max_ht,
				supported_channels: chans,
				/* rtw89/iw 无 mesh point 接口类型 → 禁用 802.11s，回程走 4-addr WDS / multi_ap_bsta */
				supports_80211s: false,
				supports_wds: true,
				woe: { supported: false, active: false }
			});
		});
		return annotate_triband_5g(radios);
	},

	cap_htmode: function(band, requested) {
		const req = '' + (requested ?? '');
		if (band == '2g') {
			const allowed_2g = [ 'HE20', 'HE40', 'HT20', 'HT40' ];
			return (req in allowed_2g) ? req : 'HE40';
		}
		/* 5G: rtw89_8852ce 为 Wi-Fi 6E（HE160/5GHz，iw phy 实测），无 EHT → EHT* 一律降 HE80 */
		if (req == 'EHT320' || req == 'EHT160' || req == 'EHT80')
			return 'HE80';
		const allowed_5g = [ 'HE20', 'HE40', 'HE80', 'HE160', 'VHT40', 'VHT80', 'HT20', 'HT40' ];
		return (req in allowed_5g) ? req : 'HE80';
	},

	set_woe: function(enable) {}
};
