Class {
	#name : 'FileouterV2',
	#superclass : 'Fileouter',
	#category : 'LeTest-Core',
	#package : 'LeTest',
	#tag : 'Core'
}

{ #category : 'private - writing' }
FileouterV2 >> addFullClass: aClass [
	| testMethod |

    testMethod := (aClass methods select: [ :method |
        method selector beginsWith: 'test'
    ]) atRandom.

	behaviors add: aClass instanceSide.
	methods addAll: {testMethod}.
]
