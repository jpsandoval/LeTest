Extension { #name : 'ClassDescription' }

{ #category : '*LeTest' }
ClassDescription >> fillSourceCodeOn: aStream [

	aStream nextPutAll: self definitionString; cr.
	
	self methods do:[ :m | 
			aStream nextPutAll: self name; 
						nextPutAll:'>>'; 
						nextPutAll: 
						m sourceCode;cr.
		].
]
