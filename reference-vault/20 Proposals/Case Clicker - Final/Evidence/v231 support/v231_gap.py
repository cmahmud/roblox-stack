"""Keep accepted receipt gestures during an authoritative stream recovery."""
def one(s,a,b):
    assert s.count(a)==1,('v231 recovery anchor',a[:100],s.count(a))
    return s.replace(a,b,1)
def apply(s):
    k=next(k for k in s if k.endswith('/TicketDeckV4'))
    a=s[k]
    a=one(a,'local function makeBatchResultQueue(defer, capacity)','local function makeBatchResultQueue(defer, capacity, ready)')
    a=one(a,'\tfunction q:pump()\n\t\tif self.current then return end',
          '\tfunction q:pump()\n\t\tif self.current or (ready and not ready()) then return end')
    a=one(a,'local batchActions=makeBatchResultQueue(task.defer,64)',
          'local batchActions=makeBatchResultQueue(task.defer,64,function() return not resyncLocked end)')
    a=one(a,'surface.receiptActionsBusy=function() return batchActions:size()>0 end',
          '''surface.receiptActionsBusy=function() return batchActions:size()>0 end
surface.resumeReceiptActions=function()
	task.defer(function() batchActions:pump() end)
end''')
    a=one(a,'''		resolvePendingOnSnapshot(msg)
		releaseAllLocks()
		return''','''		resolvePendingOnSnapshot(msg)
		releaseAllLocks()
		if surface.resumeReceiptActions then surface.resumeReceiptActions() end
		return''')
    s[k]=a
    return s

