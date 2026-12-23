import csv,glob,collections
def rows(pattern):
 return csv.DictReader(open(glob.glob(pattern)[0],encoding='utf-8-sig'))
master={r['catalogue_key']:r for r in rows('../*L6/Catalogue*/*Master*csv')}
out=[]
for r in rows('Backups/*csv'):
 k=r['catalogue_key'];m=master[k];a=r['roblox_asset_id'];t=m['asset_type_id']
 assert m['roblox_asset_id']==a and (not a or r['creator_id']=='1')
 hold=r['l8_thumbnail_access']=='known_partner_artwork_hold'
 path='unresolved' if not a else 'partner_hold' if hold else 'gear_blocked' if t=='19' else 'classic_face' if t=='18' else 'layered' if 64<=int(t)<=72 else 'rigid_accessory' if int(t) in [8,*range(41,48)] else 'unsupported'
 supported=path=='rigid_accessory'
 wear=a in '10476359 11884330 1365767 628771505 172309919 1029025'.split()
 reason={'partner_hold':'known_partner_artwork_hold','unresolved':'unresolved','gear_blocked':'gear_preview_requires_tool_insert','rigid_accessory':''}.get(path,'not_supported_in_L9')
 if r['thumbnail_provider_status']=='Pending':reason='thumbnail_pending_only'
 out.append([k,r['item_name'],a,r['creator_id'],t,r['category'],r['limited_class'],'yes' if a else 'no','yes' if r['l8_thumbnail_access']=='native_reference_eligible' else 'no',path,'yes' if supported else 'no','untested','R6|R15' if supported else '', 'untested','L8 allowlist only; fit unverified' if wear else 'no','not eligible',reason,'L9 revision 2; L8 Asset Coverage + L6 Master by catalogue_key; provider '+r['thumbnail_provider_status']+('; L8 TicketDeckV4 assetsAllowed' if wear else '')])
assert len(out)==2644 and len({r[2] for r in out if r[2]})==2573
print(collections.Counter(r[9] for r in out),collections.Counter(r[8] for r in out))
with open('Evidence/Case Clicker - L9 Asset Coverage.csv','w',newline='') as f:
 w=csv.writer(f);w.writerow('catalogue_key item_name roblox_asset_id creator_id asset_type_id category limited_class metadata_verified thumbnail_available preview_3d_path preview_3d_supported_in_code preview_3d_rendered_in_studio rigs_supported_in_code rigs_rendered_in_studio temporary_equip_verified reward_eligibility hold_or_failure_reason evidence'.split());w.writerows(out)
